# Add-on Home Assistant : image client unique MyElectricalData (nginx + API) + un script de démarrage.
# Pour changer de version : modifier BUILD_UPSTREAM ici et "version" dans config.yaml.
ARG BUILD_UPSTREAM="2.60.3"
FROM ghcr.io/myelectricaldata/myelectricaldata_new/client:${BUILD_UPSTREAM}

COPY run.sh /ha-run.sh
COPY migrate-old-db.sh /ha-migrate-old-db.sh
COPY ha-import-v1.py /ha-import-v1.py
COPY ha-reset-option.py /ha-reset-option.py
RUN chmod 755 /ha-run.sh /ha-migrate-old-db.sh

# tini reste PID 1, comme dans l'image d'origine ; /ha-run.sh lit les options puis lance /entrypoint.sh
ENTRYPOINT ["/usr/bin/tini", "--", "/ha-run.sh"]
