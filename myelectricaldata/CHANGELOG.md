# Changelog

## 2.77.0 (2027-01-02)

Mise à jour vers l'image client MyElectricalData 2.77.0. [Détail des changements](https://github.com/MyElectricalData/myelectricaldata_new/compare/2.76.0...2.77.0)

### Nouveautés

* **api:** MED-316 / prix absent signalé sur les lignes Charge'Heures (missing_prices)
* **api:** MED-316 / règles de calcul des offres dans la réponse du catalogue (offer_rules), closes [#295](https://github.com/MyElectricalData/myelectricaldata_new/issues/295)
* **api:** MED-338 / source remplie quand la synchronisation confirme un prix inchangé
* **codex:** MED-316 / job [#1](https://github.com/MyElectricalData/myelectricaldata_new/issues/1) : Tu écris des tests AVANT le code (phase rouge). N'implémente RIEN dans a
* **codex:** MED-338 / job [#1](https://github.com/MyElectricalData/myelectricaldata_new/issues/1) : Tu écris des tests AVANT le code (phase rouge), pour l'API. N'implémente
* **codex:** MED-338 / job [#2](https://github.com/MyElectricalData/myelectricaldata_new/issues/2) : Tu écris des tests AVANT le code (phase rouge), pour l'écran d'administr
* **codex:** MED-340 / job [#1](https://github.com/MyElectricalData/myelectricaldata_new/issues/1) : TÂCHE MED-340, phase TEST : écrire UNIQUEMENT des tests (aucun code de p
* **codex:** MED-340 / job [#2](https://github.com/MyElectricalData/myelectricaldata_new/issues/2) : TÂCHE MED-340, phase TEST : écrire UNIQUEMENT des tests pytest (aucun co
* **export:** MED-340 / calcul du coût en euros dans un module commun
* **export:** MED-340 / coût en euros vers VictoriaMetrics, InfluxDB et MQTT
* **web:** MED-338 / sources à remplir annoncées dans l aperçu, bouton actif sans changement de prix
* **web:** MED-340 / case coût en euros, avertissements et rattrapage du coût seul

### Corrections

* **api:** MED-316 / adresse d'une fiche de prix encodée selon la RFC 3986
* **api:** MED-316 / adresse encodée aussi pour les grilles synchronisées, port et ancienne source
* **export:** MED-340 / calendrier demandé pour le coût seulement si une offre est choisie
* **export:** MED-340 / corrections de la revue du coût en euros

## 2.76.0 (2027-01-01)

Mise à jour vers l'image client MyElectricalData 2.76.0. [Détail des changements](https://github.com/MyElectricalData/myelectricaldata_new/compare/2.75.0...2.76.0)

### Nouveautés

* **api:** MED-322 / calendrier EJP lu chez EDF, une requête par saison, route /ejp/days
* **api:** MED-322 / synchro du calendrier EJP dans le client, planifiée et à la lecture d'une page
* **codex:** MED-322 / job [#1](https://github.com/MyElectricalData/myelectricaldata_new/issues/1) : Projet MyElectricalData (FastAPI dans apps/api, React/Vite/vitest dans a
* **codex:** MED-336 / job [#1](https://github.com/MyElectricalData/myelectricaldata_new/issues/1) : Tu écris UNIQUEMENT DES TESTS (phase rouge d'un TDD) pour la tâche MED-3
* MED-322 / règle EJP commune aux exports et au web, jour sans calendrier inconnu

### Corrections

* **api:** MED-322 / calendrier ejp synchronisé pour un pdl inactif exporté vers mqtt ou victoriametrics
* **api:** MED-322 / exports d'un PDL en EJP en heures normales et de pointe, d'après le calendrier d'EDF
* **api:** MED-322 / exports ejp avec un calendrier incomplet, sans perte ni doublon
* **api:** MED-336 / création de compte par un administrateur et envoi réel du lien de mot de passe
* **api:** MED-336 / un seul lien valable après deux envois simultanés, rôle supprimé nommé
* **client:** MED-318 / heures creuses sans plage habituelle, même partage que les pages dans tous les exports
* **web:** MED-322 / garde visible la ligne de puissance souscrite loin des pics
* **web:** MED-322 / page euro au prix de pointe les vrais jours ejp
* **web:** MED-322 / page kwh d'un pdl en ejp en heures normales et de pointe
* **web:** MED-322 / pas de mention tempo pour une offre ejp, page kwh testée de bout en bout
* **web:** MED-322 / simulateur ejp sur le calendrier d'edf
* **web:** MED-335 / « Proposer un nouveau fournisseur » garde la saisie en cours
* **web:** MED-335 / corrections de revue sur l'import et l'envoi des grilles
* **web:** MED-335 / dates de grille affichées et envoyées en jours de Paris
* **web:** MED-335 / import et export des offres en jours de Paris, closes [#301](https://github.com/MyElectricalData/myelectricaldata_new/issues/301)
* **web:** MED-336 / annonce le vrai résultat de la création de compte et de l’envoi du lien
* **web:** MED-337 / clôture liée à la grille la plus ancienne du fichier, sélection globale complète
* **web:** MED-337 / grille historique gardée à l'import, groupe d'un type vide créé, suppressions annoncées à raison
* **web:** MED-337 / la clôture d'une grille suit la nouvelle grille importée
* **web:** MED-337 / un groupe laissé vide ne bloque plus la soumission

## 2.75.0 (2027-01-01)

Mise à jour vers l'image client MyElectricalData 2.75.0. [Détail des changements](https://github.com/MyElectricalData/myelectricaldata_new/compare/2.74.0...2.75.0)

### Nouveautés

* **ha:** MED-328 / signale les jours manquants du panneau Énergie
* **web:** MED-328 / affiche les jours manquants du panneau Énergie

### Corrections

* **api:** MED-331 / aucune adresse mail dans les journaux de la passerelle
* **api:** MED-331 / contenu reçu et erreurs HTTP hors des journaux
* **api:** MED-331 / saisies non reconnues hors des journaux (callback Enedis, lots, erreurs de mail)
* **api:** MED-331 / valeur refusée par asyncpg masquée dans les journaux
* **api:** MED-74 / ne ressert plus une liste d'offres d'époque inconnue
* **client:** MED-330 / arrête la synchro d'un PDL partagé retiré en cours de route
* **client:** MED-330 / efface du constat des jours un PDL partagé retiré
* **client:** MED-330 / garde l'heure de reprise du quota quand le partage est retiré
* **client:** MED-330 / n'écrit plus contrat, adresse et puissance max d'un partage retiré
* **export:** MED-330 / arrête les lots restants d'un partage retiré pendant l'envoi
* **export:** MED-330 / n'envoie plus à VictoriaMetrics un PDL partagé retiré pendant l'export
* **ha:** MED-328 / jours refusés par Home Assistant et pertes d'un import Complet
* **ha:** MED-328 / une vérification impossible ne cache plus l'alerte précédente
* **web:** MED-328 / relit le constat des jours manquants après un enregistrement

### Performances

* **api:** MED-74 / publie au retour de Valkey une écriture du catalogue manquée
* **api:** MED-74 / sert la liste des offres en gzip depuis un cache partagé

## 2.74.0 (2026-12-31)

Mise à jour vers l'image client MyElectricalData 2.74.0. [Détail des changements](https://github.com/MyElectricalData/myelectricaldata_new/compare/2.73.1...2.74.0)

### Nouveautés

* **web:** MED-302 / licence des données affichée avant l'envoi d'une contribution

## 2.73.1 (2026-12-31)

Mise à jour vers l'image client MyElectricalData 2.73.1. [Détail des changements](https://github.com/MyElectricalData/myelectricaldata_new/compare/2.73.0...2.73.1)

### Corrections

* **client:** MED-325 / les longues plages de relevés s'écrivent par lots
* **client:** MED-325 / retrait d'un partage et écriture des relevés ne se croisent plus, closes [#302](https://github.com/MyElectricalData/myelectricaldata_new/issues/302)
* **client:** MED-325 / un PDL retiré pendant une lecture ne revient pas en base
* **client:** MED-325 / une écriture ratée n'empêche plus les blocs suivants
* **client:** persister les relevés lus par les routes de lecture ([#302](https://github.com/MyElectricalData/myelectricaldata_new/issues/302))

## 2.73.0 (2026-12-31)

Mise à jour vers l'image client MyElectricalData 2.73.0. [Détail des changements](https://github.com/MyElectricalData/myelectricaldata_new/compare/2.72.0...2.73.0)

### Nouveautés

* **api:** MED-300 / colonnes de source des prix et reprise du Tarif Bleu et de Tempo
* **api:** MED-300 / empreinte des grilles EDF passées, archives relues à l'identique
* **api:** MED-300 / source de chaque prix dans le catalogue, les scrapers, les contributions et la synchro
* **web:** MED-300 / lecture déclarée et page de l'offre montrées au relecteur

### Corrections

* **api:** MED-300 / la migration de la source suit celle des annonces (MED-317)
* **api:** MED-300 / la source ne suit jamais un prix qu'elle ne prouve pas
* **demo:** MED-323 / date les pics de puissance et aligne le contrat de secours
* **demo:** MED-323 / rend les mesures du compte démo aux unités réelles d'Enedis

## 2.72.0 (2026-12-31)

Mise à jour vers l'image client MyElectricalData 2.72.0. [Détail des changements](https://github.com/MyElectricalData/myelectricaldata_new/compare/2.71.3...2.72.0)

### Nouveautés

* **announcements:** MED-317 / messages d'information de la passerelle et relais client
* **web:** MED-317 / bandeau d'information et page Administration, Messages

### Corrections

* **announcements:** MED-317 / trois défauts trouvés à la revue croisée

## 2.71.3 (2026-12-31)

Mise à jour vers l'image client MyElectricalData 2.71.3. [Détail des changements](https://github.com/MyElectricalData/myelectricaldata_new/compare/2.71.2...2.71.3)

### Corrections

* **api:** MED-311 / exports au tarif du fournisseur, week-end, jours fériés, FlexiWatt et Pointe Mobile
* **api:** MED-311 / reprise après relevé quotidien ou vieille de 30 jours, jours cochés sans plage, jour réduit au capteur
* **web:** MED-313 / la courbe détaillée ombre les heures creuses de l'offre
* **web:** MED-313 / la page kWh dit la règle d'heures creuses appliquée
* **web:** MED-313 / mention de la règle plus lisible, écart connu des exports documenté
* **web:** MED-313 / page kWh, corrections de la revue
* **web:** MED-313 / page kWh, répartition HC/HP selon l'offre et à l'heure de Paris
* **web:** MED-319 / boutons de comparaison dans le cadre en petite largeur
* **web:** MED-319 / calendrier de la courbe juste à l'ouest de Greenwich
* **web:** MED-319 / comparaison « Semaine -1 » et « Année -1 » du jour affiché
* **web:** MED-319 / courbe et comparaisons justes les jours de changement d'heure
* **web:** MED-319 / datetime de l'export et page Production à l'heure de Paris
* **web:** MED-319 / l'export d'une carte annuelle contient les relevés de son total
* **web:** MED-319 / la comparaison choisie survit à un rechargement de la courbe
* **web:** MED-319 / mois des courbes annuelles sans le fuseau du navigateur
* **web:** MED-320 / la case Zen Flex décochée reste visible jusqu'à l'enregistrement
* **web:** MED-320 / la case Zen Flex par type de jour n'apparaît que si elle sert
* **web:** MED-320 / la case Zen Flex reste visible après une relecture en échec ou un décochage en cours d'envoi

### Refactorisation

* **api:** MED-311 / jours fériés nationaux partagés entre la prévision Tempo et les règles des offres
* **web:** MED-313 / règle d'heures creuses de l'offre partagée entre les pages

## 2.71.2 (2026-12-31)

Mise à jour vers l'image client MyElectricalData 2.71.2. [Détail des changements](https://github.com/MyElectricalData/myelectricaldata_new/compare/2.71.1...2.71.2)

### Corrections

* **api:** MED-314 / un lot de contributions annonce ce qui est réellement écrit
* **api:** MED-314 / un type d'offre illisible n'emporte plus tout le lot proposé
* **api:** MED-314 / une contribution mal formée est refusée clairement
* **api:** MED-314 / une erreur qui emporte tout le lot n'annonce plus rien de traité
* **web:** MED-308 / date impossible écartée, moitiés d'un même mois distinguées
* **web:** MED-308 / l'infobulle d'un mois double tient sur un écran de mobile
* **web:** MED-308 / la page Euro compte l'heure répétée du passage à l'heure d'hiver
* **web:** MED-308 / la répartition HC/HP en kWh compte l'heure répétée d'octobre
* **web:** MED-308 / un mois coupé en deux a deux points nommés sur la page Euro
* **web:** MED-310 / la phrase sur les prix dit le cas de l'offre actuelle close
* **web:** MED-310 / le simulateur attend le compteur et garde le pas de la mesure
* **web:** MED-310 / le simulateur compte les heures creuses à la demi-heure et toutes les plages
* **web:** MED-310 / le simulateur compte les jours cochés entièrement en heures creuses
* **web:** MED-310 / le simulateur dit que les offres sont calculées aux prix d'aujourd'hui
* **web:** MED-310 / retire les émojis illisibles des titres du PDF d'une offre
* **web:** MED-314 / le bilan d'un lot distingue les échecs et tient sur mobile
* **web:** MED-314 / nom des contributions lisible aussi sur tablette
* **web:** MED-314 / une modification déjà approuvée ailleurs n'est plus dite « non appliquée »

### Performances

* **api:** MED-314 / un lot ne relit plus un contributeur déjà connu

### Refactorisation

* **web:** MED-310 / sort le calcul heures creuses du simulateur dans un module pur

## 2.71.1

- Mise à jour vers l'image client 2.71.1.

## 2.70.0

- Mise à jour vers l'image client 2.70.0.

## 2.68.3

- Mise à jour vers l'image client 2.68.3.

## 2.64.2

- Mise à jour vers l'image client 2.64.2.

## 2.64.1

- Mise à jour vers l'image client 2.64.1.

## 2.64.0

- Mise à jour vers l'image client 2.64.0.

## 2.63.4

- Mise à jour vers l'image client 2.63.4.

## 2.63.2

- Mise à jour vers l'image client 2.63.2.

## 2.62.1

- Mise à jour vers l'image client 2.62.1.

## 2.60.3.2

- Interface dans la barre latérale de Home Assistant (ingress) : la fenêtre reste dans Home Assistant. Le front est recompilé avec un petit correctif (`patches/ingress.patch`).
- Le port 8100 (accès direct, sans connexion) est désactivé par défaut.
- Journal de l'import V1 plus détaillé (lignes `[Import V1]`).

## 2.60.3.1

- Import de l'historique V1 (`cache.db`) trouvé dans le dossier de config de l'add-on (par exemple `old/cache.db`), après la première synchronisation.
- L'option de récupération se remet sur « off » une fois l'import terminé.

## 2.60.3

- Mise à jour vers l'image client 2.60.3.

## 2.60.1

- Première version : image client MyElectricalData 2.60.1, base SQLite dans /config.
- Option « Récupérer l'ancienne base (une seule fois) » : copie la base d'un autre add-on et affiche les dossiers dans le journal.
