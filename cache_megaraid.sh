#!/bin/bash
# cache_megaraid.sh - run by root cron/systemd, updates the cache

CACHE_FILE="/var/tmp/megacli_cache.txt"

/usr/bin/megacli -PDList -aALL > "$CACHE_FILE" 2>/dev/null
chown zabbix:zabbix "$CACHE_FILE"
chmod 644 "$CACHE_FILE"
