#!/bin/sh
set -eu
cd "$(dirname "$0")"
test -f ../jshERP-boot/docs/jsh_erp.sql || { echo 'Missing jshERP-boot/docs/jsh_erp.sql' >&2; exit 1; }
if [ ! -f .env ]; then
  umask 077
  secret() { od -An -N24 -tx1 /dev/urandom | tr -d ' \n'; }
  printf 'DB_ROOT_PASSWORD=%s\nDB_PASSWORD=%s\nREDIS_PASSWORD=%s\nWEB_PORT=18080\nMYSQL_PORT=23306\nREDIS_PORT=26379\n' "$(secret)" "$(secret)" "$(secret)" >.env
fi
umask 077
grep -E '^(DB_PASSWORD|REDIS_PASSWORD|MYSQL_PORT|REDIS_PORT)=' .env | tr -d '\r' >.idea-db.properties
case "${1:-}" in
  --init-only) exit 0 ;;
  --dev|'') docker compose up -d --wait mysql redis ;;
  --full) docker compose -f compose.yaml up -d --build --wait
          echo "Open http://$(docker compose -f compose.yaml port web 80)/" ;;
  *) echo 'Usage: sh start.sh [--dev|--full|--init-only]' >&2; exit 2 ;;
esac
