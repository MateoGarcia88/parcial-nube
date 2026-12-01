#!/bin/sh
set -eu

TEMPLATE=/opt/app/index.html.tpl
OUTPUT=/usr/share/nginx/html/index.html

CURSO="${CURSO:-Computación en la nube}"
GRUPO="${GRUPO:-N/A}"
TASK_ID="${TASK_ID:-}"
AZ="${AZ:-}"

# En ECS (Fargate o EC2) el agente inyecta ECS_CONTAINER_METADATA_URI_V4.
# /task devuelve TaskARN y AvailabilityZone.
if [ -n "${ECS_CONTAINER_METADATA_URI_V4:-}" ]; then
  if META="$(wget -q -T 3 -O - "${ECS_CONTAINER_METADATA_URI_V4}/task" 2>/dev/null)"; then
    [ -z "$TASK_ID" ] && TASK_ID="$(printf '%s' "$META" | jq -r '.TaskARN // empty' | awk -F/ '{print $NF}')"
    [ -z "$AZ" ] && AZ="$(printf '%s' "$META" | jq -r '.AvailabilityZone // empty')"
  else
    echo "WARN: no se pudo leer ${ECS_CONTAINER_METADATA_URI_V4}/task" >&2
  fi
fi

TASK_ID="${TASK_ID:-local}"
AZ="${AZ:-local}"

# Escapa un valor para usarlo como reemplazo en sed (delimitador |)
# y para insertarlo como texto HTML.
esc() {
  printf '%s' "$1" \
    | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' \
    | sed -e 's/[\\|&]/\\&/g'
}

sed \
  -e "s|__CURSO__|$(esc "$CURSO")|g" \
  -e "s|__GRUPO__|$(esc "$GRUPO")|g" \
  -e "s|__TASK_ID__|$(esc "$TASK_ID")|g" \
  -e "s|__AZ__|$(esc "$AZ")|g" \
  "$TEMPLATE" > "$OUTPUT"

echo "Curso=${CURSO} Grupo=${GRUPO} TaskID=${TASK_ID} AZ=${AZ}"

exec nginx -g 'daemon off;'
