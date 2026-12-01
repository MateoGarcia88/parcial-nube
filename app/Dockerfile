FROM public.ecr.aws/docker/library/nginx:1.27-alpine

# jq para leer el JSON del endpoint de metadatos de ECS
RUN apk add --no-cache jq

# Valores por defecto; se pueden sobreescribir con -e / en la task definition
ENV CURSO="Computación en la nube" \
    GRUPO="Grupo 1"

# Plantilla del HTML (con placeholders); el entrypoint genera el index.html final
COPY index.html /opt/app/index.html.tpl
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1/ || exit 1

ENTRYPOINT ["/entrypoint.sh"]
