# MyElectricalData

Client MyElectricalData V2 (mode client) : l'interface web et l'API tournent dans un seul conteneur,
construit à partir de l'image `ghcr.io/myelectricaldata/myelectricaldata_new/client`.

## Démarrage

1. Créez un compte sur <https://www.v2.myelectricaldata.fr>, donnez le consentement Enedis, puis
   récupérez le client ID et le client secret (Paramètres > API).
2. Renseignez `MED_CLIENT_ID` et `MED_CLIENT_SECRET` dans les options de l'add-on, puis démarrez-le.
3. Ouvrez l'interface sur `http://<adresse de Home Assistant>:8100` (bouton « Ouvrir l'interface web »).
   Le premier démarrage construit l'image, ce qui peut prendre quelques minutes.
4. Créez votre compte local dans l'interface, ajoutez votre PDL, puis configurez l'export MQTT ou
   Home Assistant (le broker `core-mosquitto` et l'URL `http://homeassistant:8123` sont préremplis).

## Données

- La base SQLite est `/config/myelectricaldata.db`, dans le dossier de config de l'add-on
  (`addon_configs/<dépôt>_myelectricaldata`, visible avec Samba ou File editor). Elle est incluse dans les sauvegardes de l'add-on.
- La clé secrète des sessions est générée au premier démarrage et gardée dans `/data`.

## Options

| Option | Rôle |
| --- | --- |
| `MED_CLIENT_ID` | Identifiant client MyElectricalData |
| `MED_CLIENT_SECRET` | Secret client MyElectricalData |
| `TZ` | Fuseau horaire (défaut `Europe/Paris`) |
| `ALLOWED_HOSTS` | Hôtes acceptés dans l'en-tête Host, séparés par des virgules (vide : tous) |

## Mise à jour de la version amont

Modifiez `BUILD_UPSTREAM` dans le `Dockerfile` et `version` dans `config.yaml` (même numéro), puis
mettez à jour l'add-on. Les numéros disponibles sont ceux des images publiées sur
<https://github.com/MyElectricalData/myelectricaldata_new/pkgs/container/myelectricaldata_new%2Fclient>.
