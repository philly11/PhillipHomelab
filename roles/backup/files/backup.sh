#!/bin/bash
# Nightly backup of server config and app data
set -euo pipefail

BACKUP_DIR=/srv/backups
DATE=$(date +%Y-%m-%d_%H%M)
KEEP_DAYS=14
FILE="$BACKUP_DIR/server-$DATE.tar.gz"

mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"

# Stop Uptime Kuma so its database isn't mid-write; always start it again
echo "Stopping Uptime Kuma"
docker stop uptime-kuma >/dev/null
trap 'docker start uptime-kuma >/dev/null; echo "Uptime Kuma started"' EXIT

echo "Creating $FILE"
tar -czf "$FILE" \
  --exclude='*/adguard/work/data/querylog.json*' \
  --exclude='*/adguard/work/data/stats.db' \
  /home/philly11/docker \
  /var/lib/docker/volumes/uptime-kuma \
  /var/lib/docker/volumes/monitoring_grafana-data \
  /etc \
  || { rc=$?; [ "$rc" -eq 1 ] || exit "$rc"; }

echo "Uploading to Backblaze with restic"
source /root/.restic-env
restic backup --quiet \
  --exclude='*/adguard/work/data/querylog.json*' \
  --exclude='*/adguard/work/data/stats.db' \
  /home/philly11/docker \
  /var/lib/docker/volumes/uptime-kuma \
  /var/lib/docker/volumes/monitoring_grafana-data \
  /etc

echo "Removing old snapshots"
restic forget --quiet --prune --keep-daily 7 --keep-weekly 4 --keep-monthly 6


echo "Deleting backups older than $KEEP_DAYS days"
find "$BACKUP_DIR" -name 'server-*.tar.gz' -mtime +"$KEEP_DAYS" -delete

echo "Done: $(du -h "$FILE" | cut -f1)"
