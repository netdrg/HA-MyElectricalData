# Changelog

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
