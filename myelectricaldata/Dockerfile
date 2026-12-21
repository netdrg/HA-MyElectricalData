# Add-on Home Assistant : client MyElectricalData (nginx + API) avec interface dans la barre latérale (ingress).
# Le front est recompilé pour fonctionner sous un chemin variable : un petit correctif (patches/ingress.patch)
# et une réécriture automatique des chemins absolus en chemins relatifs (patches/relative-paths.sh).
# Pour changer de version : modifier BUILD_UPSTREAM ici et "version" dans config.yaml (fait automatiquement par le workflow).
ARG BUILD_UPSTREAM="2.60.3"

FROM node:20-alpine AS web
ARG BUILD_UPSTREAM
RUN apk add --no-cache curl patch
WORKDIR /src
COPY patches/ /tmp/patches/
RUN curl -fsSL "https://codeload.github.com/MyElectricalData/myelectricaldata_new/tar.gz/refs/tags/${BUILD_UPSTREAM}" -o /tmp/web.tar.gz && \
    tar -xzf /tmp/web.tar.gz --strip-components=1 "myelectricaldata_new-${BUILD_UPSTREAM}/apps" && \
    patch -p1 --fuzz=0 < /tmp/patches/ingress.patch && \
    sh /tmp/patches/relative-paths.sh /src
WORKDIR /src/apps/web
RUN npm ci --no-audit --no-fund && npm run build -- --base=./

FROM ghcr.io/myelectricaldata/myelectricaldata_new/client:${BUILD_UPSTREAM}

# L'API est jointe par un chemin relatif (./api), résolu à partir de la balise <base> ajoutée par nginx
ENV VITE_API_BASE_URL=./api

RUN rm -rf /usr/share/nginx/html
COPY --from=web /src/apps/web/dist/ /usr/share/nginx/html/
COPY ha-nginx.conf /etc/nginx/conf.d/ha-ingress.conf

COPY run.sh /ha-run.sh
COPY migrate-old-db.sh /ha-migrate-old-db.sh
COPY ha-import-v1.py /ha-import-v1.py
COPY ha-reset-option.py /ha-reset-option.py
RUN chmod 755 /ha-run.sh /ha-migrate-old-db.sh

# tini reste PID 1, comme dans l'image d'origine ; /ha-run.sh lit les options puis lance /entrypoint.sh
ENTRYPOINT ["/usr/bin/tini", "--", "/ha-run.sh"]
