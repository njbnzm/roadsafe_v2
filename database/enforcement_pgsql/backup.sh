#!/bin/bash
set -euo pipefail
umask 077
root=${BACKUP_DIR:-/var/backups/roadsafe/enforcement}
mode=${1:-manual}
case "$mode" in manual|daily) ;; *) exit 2;; esac
mkdir -p "$root/$mode"
cd "$root/$mode"
exec 9>.lock
flock -n 9 || exit 1
name="roadsafe_$(date -u +%Y%m%dT%H%M%S%NZ).dump"
tmp=$(mktemp .partial.XXXXXXXX)
trap 'rm -f -- "$tmp"' EXIT
pg_dump -w -Fc -d roadsafe_enforcement -f "$tmp"
pg_restore --list "$tmp" >/dev/null
pg_restore --file=/dev/null "$tmp"
mv "$tmp" "$name"
sha256sum "$name" > "$name.sha256"
echo "Verified archive $PWD/$name"
if [[ $mode != manual ]]; then
 keep=7
 mapfile -t files < <(find . -maxdepth 1 -name 'roadsafe_*.dump.sha256' -type f | LC_ALL=C sort -r)
 for hash in "${files[@]:keep}"; do
   rm -- "${hash%.sha256}" "$hash"
 done
fi
