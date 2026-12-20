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

Les options d'un add-on n'ont pas de bouton : l'option **« Récupérer l'ancienne base (une seule fois) »** en tient lieu.

1. Activez l'option, enregistrez, puis redémarrez l'add-on.
2. Au démarrage, le script cherche `myelectricaldata*.db` dans les dossiers des autres add-ons (accès en lecture seule),
   sauvegarde la base actuelle (`myelectricaldata.db.bak-<date>` dans le même dossier), puis copie l'ancienne à sa place.
3. Le journal de l'add-on affiche les dossiers concernés, par exemple `addon_configs/xxxxxxxx_enedisgateway2mqtt` (ancien add-on) et
   `addon_configs/xxxxxxxx_myelectricaldata` (celui-ci), avec le contenu du dossier. Ils sont visibles avec Samba ou File editor.
4. L'option se remet sur « off » toute seule. Si ce n'est pas le cas, remettez-la vous-même.

Si plusieurs anciennes bases sont trouvées, le journal les liste : indiquez alors le nom du dossier voulu dans
`ANCIENNE_BASE_DOSSIER` et recommencez. L'ancienne base n'est jamais modifiée ni supprimée.

## Options

| Option | Rôle |
| --- | --- |
| `MED_CLIENT_ID` | Identifiant client MyElectricalData |
| `MED_CLIENT_SECRET` | Secret client MyElectricalData |
| `TZ` | Fuseau horaire (défaut `Europe/Paris`) |
| `ALLOWED_HOSTS` | Hôtes acceptés dans l'en-tête Host, séparés par des virgules (vide : tous) |
| `RECUPERER_ANCIENNE_BASE` | Interrupteur à usage unique : récupère l'ancienne base au prochain démarrage |
| `ANCIENNE_BASE_DOSSIER` | Dossier de l'ancien add-on, seulement si plusieurs bases sont trouvées |

## Mise à jour de la version amont

Modifiez `BUILD_UPSTREAM` dans le `Dockerfile` et `version` dans `config.yaml` (même numéro), puis
mettez à jour l'add-on. Les numéros disponibles sont ceux des images publiées sur
<https://github.com/MyElectricalData/myelectricaldata_new/pkgs/container/myelectricaldata_new%2Fclient>.
