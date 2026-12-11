#!/bin/sh
# Fetches departure board JSON from the Rejseplanen API and atomically updates
# the local file served by Nginx to prevent partial reads by connected clients.

ACCESS_ID="TOKEN"
STOP_ID="STOP_ID"
OUT="/var/www/html/rozklad.json"

curl -fsSL "https://www.rejseplanen.dk/api/departureBoard?accessId=${ACCESS_ID}&id=${STOP_ID}&format=json" \
  -o "${OUT}.tmp" && mv "${OUT}.tmp" "${OUT}"