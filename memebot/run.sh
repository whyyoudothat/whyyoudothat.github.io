#!/bin/bash
# Startet den Papiertest neu, falls er abstuerzt, bis die Endzeit erreicht ist.
# ./run.sh 2026-12-22T18:00:00+01:00 data
cd "$(dirname "$0")" || exit 1
end=$(date -d "$1" +%s)
while [ "$(date +%s)" -lt "$end" ]; do
  python3 -u bot.py --until "$1" --data "${2:-data}" && break
  echo "Absturz, Neustart in 3 s"; sleep 3
done
