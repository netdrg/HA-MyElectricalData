name: Mise à jour depuis MyElectricalData

on:
  schedule:
    - cron: "17 */6 * * *"   # toutes les 6 heures
  workflow_dispatch:          # lancement manuel possible

permissions:
  contents: write

jobs:
  update:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Chercher une nouvelle version
        id: upd
        run: bash scripts/update-upstream.sh

      - name: Enregistrer la mise à jour
        if: steps.upd.outputs.updated == 'true'
        run: |
          git config user.name "github-actions[bot]"
          git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
          git add -A
          git commit -m "Mise à jour vers MyElectricalData ${{ steps.upd.outputs.version }}"
          git push

      # Tourne à chaque exécution : crée la release de la version actuelle si elle n'existe pas encore
      - name: Créer la release si elle manque
        env:
          GH_TOKEN: ${{ github.token }}
        run: |
          VERSION="$(sed -n 's/^version: "\(.*\)"$/\1/p' myelectricaldata/config.yaml)"
          if [ -z "$VERSION" ]; then
            echo "Version introuvable dans config.yaml" >&2
            exit 1
          fi
          if gh release view "$VERSION" >/dev/null 2>&1; then
            echo "La release $VERSION existe déjà."
            exit 0
          fi
          gh release create "$VERSION" \
            --target "$(git rev-parse HEAD)" \
            --title "MyElectricalData $VERSION" \
            --notes "Add-on MyElectricalData basé sur l'image client $VERSION.

          Code source de cette version côté MyElectricalData : https://github.com/MyElectricalData/myelectricaldata_new/tree/$VERSION"
