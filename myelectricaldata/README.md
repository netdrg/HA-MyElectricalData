# MyElectricalData (add-on Home Assistant)

![Version](https://img.shields.io/badge/dynamic/yaml?label=Version&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2Fnetdrg%2FHA-MyElectricalData%2Fmain%2Fmyelectricaldata%2Fconfig.yaml)
![Arch](https://img.shields.io/badge/dynamic/yaml?color=success&label=Arch&query=%24.arch&url=https%3A%2F%2Fraw.githubusercontent.com%2Fnetdrg%2FHA-MyElectricalData%2Fmain%2Fmyelectricaldata%2Fconfig.yaml)

Version de l'image client MyElectricalData : **<!-- VERSION -->2.64.2<!-- /VERSION -->**

## À propos

MyElectricalData V2 synchronise vos données Linky d'Enedis et peut les exporter vers Home Assistant, MQTT et VictoriaMetrics.
Cet add-on fait tourner le client (interface web et API dans un seul conteneur) à partir de l'image
`ghcr.io/myelectricaldata/myelectricaldata_new/client`. [Source de MyElectricalData V2](https://github.com/MyElectricalData/myelectricaldata_new)

Ce dépôt suit les nouvelles versions de MyElectricalData : une version, un commit, une release.

## Installation

1. Ajoutez ce dépôt à Home Assistant (Paramètres > Add-ons > Boutique > ⋮ > Dépôts), ou cliquez sur le bouton ci-dessous :
   [![Ouvrir mon Home Assistant et ajouter ce dépôt.](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fnetdrg%2FHA-MyElectricalData)
2. Installez l'add-on **MyElectricalData**.
3. Renseignez `MED_CLIENT_ID` et `MED_CLIENT_SECRET` dans l'onglet Configuration, puis cliquez sur **Enregistrer**.
4. Démarrez l'add-on. Le premier démarrage construit l'image et compile l'interface, ce qui peut prendre plusieurs minutes.
5. Vérifiez le journal, puis cliquez sur **Ouvrir l'interface web** et activez **Afficher dans la barre latérale** : l'interface s'affiche dans la fenêtre de Home Assistant.

## Configuration

Créez un compte sur le portail V2, donnez le consentement Enedis pour chaque compteur à synchroniser, puis copiez
vos identifiants client V2 dans les options. [Portail MyElectricalData V2](https://www.v2.myelectricaldata.fr)

| Option | Défaut | Description |
|--------|--------|-------------|
| `MED_CLIENT_ID` | vide | Identifiant client V2, donné par le portail |
| `MED_CLIENT_SECRET` | vide | Secret client V2, donné par le portail |
| `TZ` | `Europe/Paris` | Fuseau horaire de l'add-on |
| `ALLOWED_HOSTS` | vide | Hôtes acceptés dans l'en-tête Host, séparés par des virgules (vide : tous) |
| `RECUPERER_ANCIENNE_BASE` | `off` | Interrupteur à usage unique : importe l'historique V1 (`cache.db`) ou copie une base V2 au prochain démarrage (voir `DOCS.md`) |
| `ANCIENNE_BASE_DOSSIER` | vide | Dossier de l'ancien add-on, seulement si plusieurs anciennes bases sont trouvées |

Configurez les exports dans l'interface. Les formulaires sont préremplis pour l'add-on Mosquitto de Home Assistant
(`core-mosquitto`, port `1883`) et pour `http://homeassistant:8123`. Pour l'export Home Assistant, utilisez l'URL de votre
Home Assistant et un jeton d'accès longue durée créé dans votre profil utilisateur.

## Accès à l'interface et sécurité

L'interface s'ouvre dans Home Assistant (ingress) : c'est Home Assistant qui contrôle l'accès, et l'entrée de la barre latérale n'est visible que des
administrateurs. Activez **Afficher dans la barre latérale** sur la page de l'add-on pour l'avoir dans le menu.

⚠ **L'interface n'a pas de connexion propre.** Le port `8100` (accès direct, hors Home Assistant) est donc **désactivé par défaut**. Si vous le publiez
dans la configuration réseau de l'add-on, toute personne de votre réseau peut lire le jeton Home Assistant et le mot de passe MQTT enregistrés : ne le faites
que sur un réseau de confiance et ne le redirigez jamais vers Internet.

## Données et sauvegardes

- La base SQLite est `/config/myelectricaldata.db`, dans le dossier de config de l'add-on. Côté Home Assistant, ce dossier est
  `addon_configs/<dépôt>_myelectricaldata` (Samba ou File editor). Il est inclus dans les sauvegardes de l'add-on.
- La clé secrète des sessions est gardée dans `/data`.
- Pour revenir en arrière, restaurez la sauvegarde de l'add-on. Les statistiques supprimées dans Home Assistant par un export
  « Complet (réinitialise) » ne sont que dans une sauvegarde complète de Home Assistant.

## Exports vers Home Assistant : à savoir

- **Un seul export Home Assistant par compteur.** Si un autre client MyElectricalData V2 exporte le même compteur, n'activez l'export
  que dans l'un des deux : les deux utilisent par défaut le préfixe de statistiques `myelectricaldata`.
- **L'export « Complet (réinitialise) »** supprime **toutes** les statistiques sous son préfixe, y compris celles d'une ancienne version et
  des compteurs absents de l'export. Pour les garder, choisissez un autre `statistic_id_prefix` avant le premier export, puis sélectionnez
  les nouvelles statistiques dans le tableau de bord Énergie (pas les deux jeux à la fois : les périodes communes seraient additionnées).

## Récupérer l'ancienne base de données

- **Vous avez un `cache.db` de l'ancien client V1 :** copiez-le dans le dossier de config de l'add-on (par exemple dans un sous-dossier `old`),
  activez `RECUPERER_ANCIENNE_BASE`, enregistrez et redémarrez. L'historique est importé en tâche de fond après la première synchronisation,
  le bilan s'affiche dans le journal (lignes `[Import V1]`, avec un message `OK` quand l'historique est bien importé), puis l'option repasse sur `off`. Le fichier n'est jamais modifié.
- **Vous avez une base V2 d'un autre add-on :** elle est copiée à la place de l'actuelle, qui est sauvegardée.

Détails dans `DOCS.md`.

## Mises à jour

Un workflow GitHub Actions vérifie toutes les 6 heures si une nouvelle version stable de l'image client est publiée. Il met alors à jour
le `Dockerfile`, `config.yaml`, `CHANGELOG.md` et ce fichier, puis crée la release correspondante.

[repository]: https://github.com/netdrg/HA-MyElectricalData
