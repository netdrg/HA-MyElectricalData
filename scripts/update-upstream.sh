#!/bin/bash
# Met à jour l'add-on quand une nouvelle version de l'image client MyElectricalData est publiée.
# Variables optionnelles (tests) : LATEST_VERSION=x.y.z, SKIP_IMAGE_CHECK=1
set -euo pipefail
cd "$(dirname "$0")/.."

ADDON=myelectricaldata
UPSTREAM_REPO=https://github.com/MyElectricalData/myelectricaldata_new.git
IMAGE=ghcr.io/myelectricaldata/myelectricaldata_new/client

current="$(sed -n 's/^ARG BUILD_UPSTREAM="\(.*\)"$/\1/p' "$ADDON/Dockerfile")"
[ -n "$current" ] || { echo "BUILD_UPSTREAM introuvable dans le Dockerfile" >&2; exit 1; }

# Dernière version stable (x.y.z) : les tags rc/beta sont ignorés
latest="${LATEST_VERSION:-$(git ls-remote --tags --refs "$UPSTREAM_REPO" \
    | sed 's#.*refs/tags/##; s#^v##' \
    | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1)}"
[ -n "$latest" ] || { echo "Aucune version trouvée sur $UPSTREAM_REPO" >&2; exit 1; }

echo "Version actuelle : $current - dernière version amont : $latest"

if [ "$(printf '%s\n%s\n' "$current" "$latest" | sort -V | tail -1)" = "$current" ]; then
    echo "Déjà à jour."
    exit 0
fi

# Ne pas publier une version dont l'image n'existe pas encore (nouvelle tentative au prochain passage)
if [ "${SKIP_IMAGE_CHECK:-0}" != "1" ] && ! docker buildx imagetools inspect "$IMAGE:$latest" >/dev/null 2>&1; then
    echo "L'image $IMAGE:$latest n'est pas encore publiée, on réessaiera plus tard."
    exit 0
fi

sed -i "s/^ARG BUILD_UPSTREAM=\".*\"$/ARG BUILD_UPSTREAM=\"$latest\"/" "$ADDON/Dockerfile"
sed -i "s/^version: \".*\"$/version: \"$latest\"/" "$ADDON/config.yaml"

{
    head -n 2 "$ADDON/CHANGELOG.md"
    printf '## %s\n\n- Mise à jour vers l'\''image client %s.\n\n' "$latest" "$latest"
    tail -n +3 "$ADDON/CHANGELOG.md"
} > "$ADDON/CHANGELOG.md.new"
mv "$ADDON/CHANGELOG.md.new" "$ADDON/CHANGELOG.md"

# Repère de version dans les README : <!-- VERSION -->x.y.z<!-- /VERSION -->
for f in README.md "$ADDON/README.md"; do
    if [ -f "$f" ]; then
        sed -i "s#<!-- VERSION -->[^<]*<!-- /VERSION -->#<!-- VERSION -->$latest<!-- /VERSION -->#g" "$f"
    fi
done

echo "Mis à jour vers $latest"
if [ -n "${GITHUB_OUTPUT:-}" ]; then
    echo "updated=true" >> "$GITHUB_OUTPUT"
    echo "version=$latest" >> "$GITHUB_OUTPUT"
fi
