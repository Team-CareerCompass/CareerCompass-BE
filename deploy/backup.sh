#!/usr/bin/env bash
# DB 백업 (#7) — pg_dump 를 gzip 으로 남기고 7일 지난 것은 지운다. setup.sh 가 cron 에 매일 03:30 으로 등록한다.
# 복원: gunzip -c <파일> | docker compose -f <deploy>/compose.yml exec -T db psql -U careercompass careercompass
set -euo pipefail
cd "$(dirname "$0")"
dir=${BACKUP_DIR:-/srv/careercompass/backups}
mkdir -p "$dir"
file="$dir/careercompass-$(date +%Y%m%d-%H%M).sql.gz"
docker compose exec -T db pg_dump -U careercompass careercompass | gzip > "$file"
find "$dir" -name 'careercompass-*.sql.gz' -mtime +7 -delete
echo "$(date -Is) $file $(du -h "$file" | cut -f1)"
