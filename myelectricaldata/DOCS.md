# MyElectricalData

Client MyElectricalData V2 (mode client) : l'interface web et l'API tournent dans un seul conteneur,
construit à partir de l'image `ghcr.io/myelectricaldata/myelectricaldata_new/client`.

## Démarrage

1. Créez un compte sur <https://www.v2.myelectricaldata.fr>, donnez le consentement Enedis, puis
   récupérez le client ID et le client secret (Paramètres > API).
2. Renseignez `MED_CLIENT_ID` et `MED_CLIENT_SECRET` dans les options de l'add-on, puis démarrez-le.
   Le premier démarrage compile l'interface, ce qui peut prendre plusieurs minutes.
3. Sur la page de l'add-on, cliquez sur **Ouvrir l'interface web**, et activez **Afficher dans la barre latérale** pour avoir
   MyElectricalData dans le menu de Home Assistant. L'interface s'ouvre dans la fenêtre de Home Assistant.
4. L'interface n'a pas de connexion propre : c'est Home Assistant qui contrôle l'accès, et l'entrée de la barre latérale n'est visible
   que des administrateurs. Ajoutez votre PDL, puis configurez l'export MQTT ou Home Assistant
   (le broker `core-mosquitto` et l'URL `http://homeassistant:8123` sont préremplis).

> **Accès direct (optionnel)** : le port `8100` est **désactivé par défaut**. Si vous le publiez dans la configuration réseau de l'add-on,
> l'interface est alors accessible **sans aucune connexion** à toute personne de votre réseau, qui peut lire le jeton Home Assistant et le mot de passe MQTT
> enregistrés. Ne l'activez que sur un réseau de confiance, et ne le redirigez jamais vers Internet.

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
3. Le journal affiche les dossiers concernés, puis des lignes `[Import V1]` qui suivent l'avancement : base V1 prise en compte, attente de la
   première synchronisation V2, période calme 1/5 à 5/5, lancement de l'import, puis le bilan chiffré et `OK : l'historique de la base V1 a bien été importé dans la base V2`.
   L'import démarre en tâche de fond après la fin de la première synchronisation (environ 5 minutes sans activité).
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
