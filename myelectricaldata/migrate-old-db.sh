#!/bin/bash
# Récupère l'ancienne base SQLite (autre add-on) dans le dossier de config de cet add-on.
# Lancé par run.sh quand l'option RECUPERER_ANCIENNE_BASE est activée.
set -euo pipefail

NEW=/config/myelectricaldata.db
OWN="${HOSTNAME/-/_}"        # nom du dossier de CET add-on côté Home Assistant

# Chemin tel que Home Assistant l'affiche (partage Samba / File editor), pas celui du conteneur
ROOT=""
for d in /app_configs /addon_configs; do
    if [ -d "$d" ]; then ROOT="$d"; break; fi
done
hostpath() {
    case "$1" in
        /config|/config/*) echo "addon_configs/$OWN${1#/config}" ;;
        *) echo "addon_configs${1#"$ROOT"}" ;;
    esac
}

echo "=== Récupération de l'ancienne base de données ==="
echo "Dossier de cet add-on côté Home Assistant : $(hostpath /config)"

# --- Cas 1 : base V1 (cache.db) -> import par l'importeur de MyElectricalData, après la 1re synchronisation ---
mapfile -t v1_files < <({
    find /config -maxdepth 3 -type f -name cache.db ! -path '/config/.import.*' 2>/dev/null
    if [ -n "$ROOT" ]; then
        find "$ROOT" -mindepth 2 -maxdepth 3 -type f -name cache.db ! -path "$ROOT/$OWN/*" 2>/dev/null
    fi
} | sort -u)

if [ "${#v1_files[@]}" -gt 1 ]; then
    echo "Plusieurs cache.db trouvés :" >&2
    for f in "${v1_files[@]}"; do echo "  - $(hostpath "$f")" >&2; done
    echo "Gardez un seul cache.db dans les dossiers des add-ons, puis relancez." >&2
    exit 1
fi
if [ "${#v1_files[@]}" -eq 1 ]; then
    echo "Base V1 trouvée : $(hostpath "${v1_files[0]}")  ($(du -h "${v1_files[0]}" | cut -f1))"
    echo "C'est la base de l'ancien client (V1) : elle n'est pas copiée, son historique est importé dans la base V2."
    echo "L'import démarre après la fin de la première synchronisation V2 (environ 5 minutes calmes), le bilan s'affichera dans ce journal."
    echo "Elle n'est jamais modifiée, et aucune donnée V2 existante n'est écrasée."
    printf '%s' "${v1_files[0]}" > /tmp/ha_v1_source
    echo "=== Import V1 programmé ==="
    exit 0
fi

# --- Cas 2 : base V2 (myelectricaldata*.db) d'un autre add-on -> copie ---
if [ -z "$ROOT" ]; then
    echo "ERREUR : le dossier des configs des autres add-ons n'est pas monté dans ce conteneur." >&2
    exit 1
fi

# Recherche de la base à récupérer
if [ -n "${ANCIENNE_BASE_DOSSIER:-}" ]; then
    if ! [[ "$ANCIENNE_BASE_DOSSIER" =~ ^[A-Za-z0-9._-]+$ ]]; then
        echo "ERREUR : nom de dossier invalide dans ANCIENNE_BASE_DOSSIER." >&2
        exit 1
    fi
    sources=("$ROOT/$ANCIENNE_BASE_DOSSIER/myelectricaldata.db")
else
    mapfile -t sources < <(find "$ROOT" -mindepth 2 -maxdepth 2 -type f -name 'myelectricaldata*.db' \
        ! -path "$ROOT/$OWN/*" 2>/dev/null | sort)
fi

if [ "${#sources[@]}" -eq 0 ] || [ ! -f "${sources[0]}" ]; then
    echo "Aucune ancienne base trouvée. Dossiers présents dans $ROOT :" >&2
    ls -1 "$ROOT" | sed 's/^/  - /' >&2
    echo "Si l'ancienne base est dans l'un de ces dossiers, indiquez son nom dans l'option ANCIENNE_BASE_DOSSIER." >&2
    exit 1
fi
if [ "${#sources[@]}" -gt 1 ]; then
    echo "Plusieurs anciennes bases trouvées :" >&2
    printf '  - %s\n' "${sources[@]}" >&2
    echo "Indiquez le nom du dossier voulu dans l'option ANCIENNE_BASE_DOSSIER, puis relancez." >&2
    exit 1
fi

SRC="${sources[0]}"
echo "Ancienne base trouvée : $(hostpath "$SRC")  ($(du -h "$SRC" | cut -f1))"
echo "Dossier de l'ancien add-on : $(hostpath "$(dirname "$SRC")")"

# Copie de travail (les dossiers des autres apps sont en lecture seule) puis sauvegarde SQLite cohérente
TMPD="$(mktemp -d /config/.import.XXXXXX)"
trap 'rm -rf "$TMPD"' EXIT
cp "$SRC" "$TMPD/old.db"
for ext in -wal -shm; do
    if [ -f "$SRC$ext" ]; then cp "$SRC$ext" "$TMPD/old.db$ext"; fi
done

STAMP="$(date +%Y%m%d-%H%M%S)"
python3 - "$TMPD/old.db" "$NEW" "$STAMP" <<'PY'
import os, sqlite3, sys

old, new, stamp = sys.argv[1:4]

def backup(src_path, dst_path):
    src = sqlite3.connect(src_path)
    dst = sqlite3.connect(dst_path)
    with dst:
        src.backup(dst)
    dst.close()
    src.close()

check = sqlite3.connect(old)
status = check.execute("PRAGMA quick_check").fetchone()[0]
tables = [r[0] for r in check.execute("SELECT name FROM sqlite_master WHERE type='table'")]
check.close()
if status != "ok" or not tables:
    sys.exit(f"ERREUR : l'ancienne base est inutilisable (quick_check={status}, {len(tables)} tables).")

# La base actuelle (souvent vide, créée au premier démarrage) est gardée en sauvegarde
if os.path.exists(new) and os.path.getsize(new) > 0:
    bak = f"{new}.bak-{stamp}"
    backup(new, bak)
    print(f"Base actuelle sauvegardée : {bak}")

tmp = new + ".tmp"
if os.path.exists(tmp):
    os.remove(tmp)
backup(old, tmp)
for ext in ("-wal", "-shm"):
    if os.path.exists(new + ext):
        os.remove(new + ext)
os.replace(tmp, new)
print(f"Base récupérée : {len(tables)} tables.")
PY

echo "Contenu de $(hostpath /config) après récupération :"
ls -lh /config | sed 's/^/  /'
echo "=== Récupération terminée ==="
