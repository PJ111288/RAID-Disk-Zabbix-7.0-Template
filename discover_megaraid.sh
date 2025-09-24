#!/bin/bash
# discover_megaraid.sh - fast discovery from cache
CACHE_FILE="/var/tmp/megacli_cache.txt"

if [ ! -r "$CACHE_FILE" ]; then
  echo '{"data":[]}'
  exit 0
fi

SLOTS=$(awk -F: '/Slot Number/ {gsub(/ /,"",$2); print $2}' "$CACHE_FILE" | sort -n -u)

echo "{"
echo "  \"data\":["
first=1
for s in $SLOTS; do
  if [ "$first" -eq 1 ]; then
    echo "    {\"{#SLOT}\":\"$s\"}"
    first=0
  else
    echo "    ,{\"{#SLOT}\":\"$s\"}"
  fi
done
echo "  ]"
echo "}"
