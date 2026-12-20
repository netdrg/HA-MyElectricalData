# MyElectricalData

Client MyElectricalData V2 (mode client) : l'interface web et l'API tournent dans un seul conteneur,
construit à partir de l'image `ghcr.io/myelectricaldata/myelectricaldata_new/client`.

## Démarrage

1. Créez un compte sur <https://www.v2.myelectricaldata.fr>, donnez le consentement Enedis, puis
   récupérez le client ID et le client secret (Paramètres > API).
2. Renseignez `MED_CLIENT_ID` et `MED_CLIENT_SECRET` dans les options de l'add-on, puis démarrez-le.
3. Ouvrez l'interface sur `http://<adresse de Home Assistant>:8100` (bouton « Ouvrir l'interface web »).
   Le premier démarrage construit l'image, ce qui peut prendre quelques minutes.
4. L'interface n'a pas de connexion : ajoutez votre PDL, puis configurez l'export MQTT ou
   Home Assistant (le broker `core-mosquitto` et l'URL `http://homeassistant:8123` sont préremplis).

> **Sécurité** : comme il n'y a pas de connexion, toute personne qui peut ouvrir le port `8100` peut lire le jeton Home Assistant et le mot de passe MQTT
> enregistrés. N'utilisez cet accès que sur un réseau de confiance, ne le redirigez pas vers Internet, et retirez le numéro de port dans la
> configuration réseau de l'add-on si vous n'en avez plus besoin.

## Données

- La base SQLite est `/config/myelectricaldata.db`, dans le dossier de config de l'add-on
  (`addon_configs/<dépôt>_myelectricaldata`, visible avec Samba ou File editor). Elle est incluse dans les sauvegardes de l'add-on.
- La clé secrète des sessions est générée au premier démarrage et gardée dans `/data`.

## Récupérer l'ancienne base de données

Les options d'un add-on n'ont pas de bouton : l'option **« Récupérer l'ancienne base / importer l'historique V1 (une seule fois) »** en tient lieu.
Elle gère deux cas, détectés automatiquement.

**Cas 1 : base de l'ancien client V1 (`cache.db`).** C'est un autre format que la base V2 : elle n'est donc pas copiée, son historique
est **importé** dans la base V2 par l'importeur de MyElectricalData.
1. Copiez le `cache.db` dans le dossier de config de l'add-on, par exemple dans un sous-dossier `old`
   (`addon_configs/<dépôt>_myelectricaldata/old/cache.db`, avec Samba ou File editor). Les identifiants `MED_CLIENT_ID` et
   `MED_CLIENT_SECRET` doivent être renseignés et les PDL consentis sur le portail V2 : l'import ne traite que les PDL connus de la V2.
2. Activez l'option, enregistrez, puis redémarrez l'add-on.
3. Le journal affiche les dossiers concernés. L'import démarre en tâche de fond après la fin de la première synchronisation
   (environ 5 minutes sans activité), et le bilan s'affiche dans le journal.
4. Quand l'import est complet, l'option repasse sur « off ». Si des PDL manquaient (« PDL ignorés »), elle reste activée et l'import est retenté au
   prochain démarrage. Le `cache.db` n'est jamais modifié, aucune donnée V2 existante n'est écrasée, et l'import peut être relancé sans risque.

**Cas 2 : base V2 (`myelectricaldata*.db`) d'un autre add-on.** Elle est copiée à la place de la base actuelle, qui est sauvegardée
(`myelectricaldata.db.bak-<date>`). L'option repasse sur « off » dès le démarrage.

Plusieurs `cache.db` (ou plusieurs bases V2) trouvés : le journal les liste et rien n'est fait. Gardez-en un seul, ou, pour une base V2,
indiquez le nom du dossier dans `ANCIENNE_BASE_DOSSIER`.

## Options

| Option | Rôle |
| --- | --- |
| `MED_CLIENT_ID` | Identifiant client MyElectricalData |
| `MED_CLIENT_SECRET` | Secret client MyElectricalData |
| `TZ` | Fuseau horaire (défaut `Europe/Paris`) |
| `ALLOWED_HOSTS` | Hôtes acceptés dans l'en-tête Host, séparés par des virgules (vide : tous) |
| `RECUPERER_ANCIENNE_BASE` | Interrupteur à usage unique : importe l'historique V1 (`cache.db`) ou copie une base V2 au prochain démarrage |
| `ANCIENNE_BASE_DOSSIER` | Dossier de l'ancien add-on, seulement si plusieurs bases V2 sont trouvées |

## Mise à jour de la version amont

Modifiez `BUILD_UPSTREAM` dans le `Dockerfile` et `version` dans `config.yaml` (même numéro), puis
mettez à jour l'add-on. Les numéros disponibles sont ceux des images publiées sur
<https://github.com/MyElectricalData/myelectricaldata_new/pkgs/container/myelectricaldata_new%2Fclient>.
