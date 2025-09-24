#!/bin/bash
# check_megaraid_disk.sh <slot> <state|media|predictive|other|debug>
SLOT="$1"
ATTR="$2"
CACHE_FILE="/var/tmp/megacli_cache.txt"

if [[ -z "$SLOT" || -z "$ATTR" ]]; then
  echo "Usage: $0 <slot> <state|media|predictive|other|debug>"
  exit 1
fi

if [ ! -r "$CACHE_FILE" ]; then
  echo "Missing"
  exit 0
fi

OUTPUT=$(awk -v slot="$SLOT" '
  $0 ~ "Slot Number:[[:space:]]*"slot"$" {flag=1}
  flag && $0 ~ /^Slot Number:/ && $0 !~ "Slot Number:[[:space:]]*"slot"$" {flag=0}
  flag {print}
' "$CACHE_FILE")

if [[ "$ATTR" == "debug" ]]; then
  echo "$OUTPUT"
  exit 0
fi

STATE=$(echo "$OUTPUT" | awk -F: '/Firmware state/ {sub(/^[ \t]+/,"",$2); print $2; exit}')
MEDIA=$(echo "$OUTPUT" | awk -F: '/Media Error Count/ {sub(/^[ \t]+/,"",$2); print $2; exit}')
PRED=$(echo "$OUTPUT" | awk -F: '/Predictive Failure Count/ {sub(/^[ \t]+/,"",$2); print $2; exit}')
OTHER=$(echo "$OUTPUT" | awk -F: '/Other Error Count/ {sub(/^[ \t]+/,"",$2); print $2; exit}')

case "$ATTR" in
  state)
    if [[ -z "$STATE" && -z "$MEDIA" && -z "$PRED" && -z "$OTHER" ]]; then
      echo "Missing"
    elif [[ -n "$MEDIA" && "$MEDIA" -gt 0 ]] || [[ -n "$OTHER" && "$OTHER" -gt 0 ]] || [[ -n "$PRED" && "$PRED" -gt 0 ]]; then
      echo "Degraded"
    elif [[ -n "$STATE" ]]; then
      echo "$STATE"
    else
      echo "Unknown"
    fi
    ;;
  media) echo "${MEDIA:-Missing}" ;;
  predictive) echo "${PRED:-Missing}" ;;
  other) echo "${OTHER:-Missing}" ;;
  *) echo "Unknown attribute"; exit 1 ;;
esac
