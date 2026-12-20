"""Importe l'historique V1 (cache.db) quand le client V2 a terminé sa première synchronisation.

L'import ne remplace jamais une donnée V2 existante et peut être relancé sans risque.
"""
import asyncio
import os
import shutil
import sqlite3
import subprocess
import sys
import tempfile
from contextlib import closing
from datetime import datetime, timedelta, timezone
from pathlib import Path

POLL = float(os.environ.get("V1_IMPORT_POLL_SECONDS", "60"))
QUIET_POLLS = int(os.environ.get("V1_IMPORT_QUIET_POLLS", "5"))
MAX_POLLS = int(os.environ.get("V1_IMPORT_MAX_POLLS", "240"))  # 4 heures au plus


def recovered_copy(cache, folder):
    """Copie le cache.db avec ses fichiers annexes et laisse SQLite annuler une écriture interrompue.

    L'importeur ouvre la source en lecture seule, ce que SQLite refuse tant qu'un journal de retour arrière est en attente.
    """
    for suffix in ("", "-journal", "-wal", "-shm"):
        sidecar = Path(f"{cache}{suffix}")
        if sidecar.is_file():
            shutil.copy(sidecar, folder)
    copy = Path(folder) / Path(cache).name
    with closing(sqlite3.connect(copy)) as db:
        db.execute("SELECT count(*) FROM sqlite_master").fetchone()
    return str(copy)


async def import_history(source):
    from sqlalchemy import select
    from sqlalchemy.exc import DBAPIError

    from scripts.import_v1 import print_report
    from src.models.client_mode import SyncStatus, SyncStatusType
    from src.models.database import async_session_maker
    from src.services.import_v1 import TargetDatabaseError, V1SchemaError, run_import, to_source_url

    # Importer pendant une synchronisation peut mélanger des points de courbe de charge de pas différents :
    # on attend donc QUIET_POLLS minutes calmes après la première synchronisation.
    quiet = 0
    last_state = None
    for _ in range(MAX_POLLS):
        if quiet >= QUIET_POLLS:
            break
        await asyncio.sleep(POLL)
        try:
            async with async_session_maker() as db:
                rows = (await db.execute(select(SyncStatus.status, SyncStatus.last_sync_at))).all()
            # Une ligne restée « en cours » après un arrêt brutal ne doit pas bloquer l'import indéfiniment
            recent = datetime.now(timezone.utc) - timedelta(hours=6)
            running = any(s == SyncStatusType.RUNNING and last and last > recent for s, last in rows)
            quiet = quiet + 1 if rows and not running else 0
            if not rows:
                state = "en attente de la première synchronisation V2"
            elif running:
                state = "synchronisation V2 en cours"
            else:
                state = f"synchronisation V2 terminée, période calme {quiet}/{QUIET_POLLS}"
        except DBAPIError:
            quiet = 0  # le client n'a pas encore créé son schéma
            state = "démarrage du client V2 en cours"
        if state != last_state:
            print(f"[Import V1] {state}", flush=True)
            last_state = state
    else:
        print("[Import V1] ABANDON : aucune synchronisation terminée (vérifiez MED_CLIENT_ID et MED_CLIENT_SECRET).")
        return False

    print("[Import V1] lancement de l'import dans la base V2", flush=True)
    try:
        async with async_session_maker() as db:
            report = await run_import(to_source_url(source), db)
    except (V1SchemaError, TargetDatabaseError) as error:
        print(f"[Import V1] REFUSÉ : {error}")
        return False
    print_report(report)
    if report.unknown_pdls:
        print("[Import V1] INCOMPLET : certains PDL de la V1 sont absents de la V2 (voir ci-dessus).")
        return False
    print("[Import V1] OK : l'historique de la base V1 a bien été importé dans la base V2.")
    return True


def main():
    source = sys.argv[1]
    print(f"[Import V1] base V1 prise en compte : {source}", flush=True)
    try:
        with tempfile.TemporaryDirectory() as folder:
            copy = recovered_copy(source, folder)
            complete = asyncio.run(import_history(copy))
    except Exception as error:  # noqa: BLE001
        # Le message d'une exception peut contenir l'URL de la source
        print(f"[Import V1] ÉCHEC ({type(error).__name__}).")
        complete = False

    if complete:
        subprocess.run([sys.executable, "/ha-reset-option.py"], check=False)
    else:
        print("[Import V1] l'option reste activée : l'import sera retenté au prochain démarrage de l'add-on.")


if __name__ == "__main__":
    os.chdir("/app")
    sys.path.insert(0, "/app")
    main()
