"""Remet l'option RECUPERER_ANCIENNE_BASE sur false via l'API du Supervisor."""
import json
import os
import sys
import urllib.request

base_url = os.environ.get("SUPERVISOR_URL", "http://supervisor")
options = json.load(open("/data/options.json"))
options["RECUPERER_ANCIENNE_BASE"] = False
body = json.dumps({"options": options}).encode()
token = os.environ.get("SUPERVISOR_TOKEN", "")

last = None
for kind in ("addons", "apps"):
    request = urllib.request.Request(
        f"{base_url}/{kind}/self/options", data=body, method="POST",
        headers={"Authorization": f"Bearer {token}", "Content-Type": "application/json"},
    )
    try:
        urllib.request.urlopen(request, timeout=10).read()
        print("Option « Récupérer l'ancienne base » remise sur off.")
        sys.exit(0)
    except Exception as exc:  # noqa: BLE001
        last = exc
sys.exit(f"Impossible de remettre l'option sur off : {last}")
