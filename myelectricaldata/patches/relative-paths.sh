#!/bin/sh
# Rend relatifs les chemins absolus du front (liens, images, manifest) pour qu'il fonctionne sous le préfixe de l'ingress.
# Remplace l'ancien correctif ligne par ligne, qui cassait dès que le code amont était réorganisé.
# Usage : relative-paths.sh <dossier contenant apps/>
set -eu
root="$1"

# href="/page" et src="/image.png" -> relatifs (les "//hôte" ne sont pas touchés) ; chaînes "/logo.png" des ternaires et des props
find "$root/apps/web/src" -name '*.tsx' ! -path '*/__tests__/*' ! -name '*.test.tsx' -exec sed -i -E \
    -e 's#(href|src)="/([A-Za-z0-9_])#\1="./\2#g' \
    -e 's#"/([A-Za-z0-9_-]+\.(png|svg|jpe?g|webp|ico|gif))"#"./\1"#g' {} +

# manifest PWA
sed -i -E 's#"(start_url|scope|src|url)": "/([^"]*)"#"\1": "./\2"#g' "$root/apps/web/public/manifest.json"
