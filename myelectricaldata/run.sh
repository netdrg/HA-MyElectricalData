#!/bin/bash
# Convertit les options de l'add-on en variables d'environnement, puis lance l'image d'origine.
set -euo pipefail

OPTIONS=/data/options.json

# Options -> variables d'environnement (valeurs protégées par shlex.quote)
if [ -f "$OPTIONS" ]; then
    eval "$(python3 - "$OPTIONS" <<'PY'
import json, shlex, sys
options = json.load(open(sys.argv[1]))
for key in ("MED_CLIENT_ID", "MED_CLIENT_SECRET", "TZ", "ALLOWED_HOSTS", "ANCIENNE_BASE_DOSSIER"):
    value = options.get(key)
    if value not in (None, ""):
        print(f"export {key}={shlex.quote(str(value))}")
if options.get("RECUPERER_ANCIENNE_BASE") is True:
    print("export RECUPERER_ANCIENNE_BASE=1")
PY
)"
fi

# Fuseau horaire
if [ -n "${TZ:-}" ] && [ -f "/usr/share/zoneinfo/$TZ" ]; then
    ln -snf "/usr/share/zoneinfo/$TZ" /etc/localtime
    echo "$TZ" > /etc/timezone
fi

# Base SQLite dans le dossier de config de l'add-on (/config), incluse dans ses sauvegardes
mkdir -p /config
export DATABASE_URL="sqlite+aiosqlite:////config/myelectricaldata.db"

# Récupération de l'ancienne base (interrupteur à usage unique dans les options)
if [ "${RECUPERER_ANCIENNE_BASE:-0}" = "1" ]; then
    /ha-migrate-old-db.sh || echo "La récupération a échoué (voir ci-dessus) : démarrage avec la base actuelle." >&2

    # Remet l'interrupteur sur « off » via l'API du Supervisor (sans effet bloquant si indisponible)
    python3 - "$OPTIONS" <<'PY' || echo "Remettez l'option « Récupérer l'ancienne base » sur off." >&2
import json, os, sys, urllib.request
options = json.load(open(sys.argv[1]))
options["RECUPERER_ANCIENNE_BASE"] = False
body = json.dumps({"options": options}).encode()
token = os.environ.get("SUPERVISOR_TOKEN", "")
last = None
for base in ("addons", "apps"):
    req = urllib.request.Request(f"http://supervisor/{base}/self/options", data=body, method="POST",
        headers={"Authorization": f"Bearer {token}", "Content-Type": "application/json"})
    try:
        urllib.request.urlopen(req, timeout=10).read()
        print("Option « Récupérer l'ancienne base » remise sur off.")
        sys.exit(0)
    except Exception as exc:
        last = exc
sys.exit(f"Impossible de remettre l'option sur off : {last}")
PY
fi

# Clé secrète persistante (sessions conservées au redémarrage), gardée dans /data
if [ ! -s /data/secret_key ]; then
    (umask 077; python3 -c 'import secrets; print(secrets.token_hex(32))' > /data/secret_key)
fi
SECRET_KEY="$(cat /data/secret_key)"
export SECRET_KEY

# Valeurs proposées par défaut dans les formulaires d'export
export VITE_DEFAULT_MQTT_BROKER="${VITE_DEFAULT_MQTT_BROKER:-core-mosquitto}"
export VITE_DEFAULT_HA_URL="${VITE_DEFAULT_HA_URL:-http://homeassistant:8123}"

if [ -z "${MED_CLIENT_ID:-}" ] || [ -z "${MED_CLIENT_SECRET:-}" ]; then
    echo "ATTENTION : renseignez MED_CLIENT_ID et MED_CLIENT_SECRET dans les options de l'add-on." >&2
    echo "Identifiants à créer sur https://www.v2.myelectricaldata.fr (Paramètres > API)." >&2
fi

exec /entrypoint.sh
