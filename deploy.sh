#!/usr/bin/env bash
# Deploy ironlog.html to tinker01, where Caddy serves it as ironlog/index.html.
#
#   ./deploy.sh          back up the live page, upload, swap into place, verify
#   ./deploy.sh --check  read-only: compare the repo copy with the served page
#
# Only committed content is deployed: this repo is the source of truth.
set -euo pipefail

HOST=tinker01
SITES=stacks/caddy/sites   # relative to the remote home directory
URL=https://ironlog.hepp.dev/
PAGE=ironlog.html

case "${1:-}" in
  ""|--check) ;;
  *) echo "Usage: $0 [--check]" >&2; exit 2 ;;
esac

cd "$(dirname "$0")"

# md5 of stdin, on macOS (md5) or Linux (md5sum).
hash() { if command -v md5sum >/dev/null; then md5sum | cut -d' ' -f1; else md5 -q; fi; }

served_hash() {
  curl -fsS --max-time 15 "$URL" | hash \
    || { echo "Could not fetch $URL. Are you on the tailnet?" >&2; exit 1; }
}

repo=$(hash < "$PAGE")
served=$(served_hash)
echo "repo:   $repo"
echo "served: $served"

if [[ "${1:-}" == "--check" ]]; then
  [[ "$repo" == "$served" ]] && { echo "In sync."; exit 0; }
  echo "Out of sync." >&2; exit 1
fi

if [[ "$repo" == "$served" ]]; then
  echo "Already deployed. Nothing to do."
  exit 0
fi

if ! git diff --quiet HEAD -- "$PAGE"; then
  echo "$PAGE has uncommitted changes. Commit them first." >&2
  exit 1
fi
if LC_ALL=C grep -q $'\r' "$PAGE"; then
  echo "$PAGE contains CR characters. Convert it to LF first." >&2
  exit 1
fi
branch=$(git rev-parse --abbrev-ref HEAD)
[[ "$branch" == main ]] || echo "Note: deploying from branch '$branch', not main."

echo "Uploading..."
scp -q "$PAGE" "$HOST:$SITES/.ironlog-index.html.new"

# Back up the live page outside the served folder, then swap the new one in
# with a single mv so a half-written file is never served.
remote=$(ssh "$HOST" "set -e
  s=$SITES
  bak=\$s/ironlog.index.html.bak-\$(date +%Y%m%d-%H%M%S)
  cp -p \$s/ironlog/index.html \$bak
  chmod 664 \$s/.ironlog-index.html.new
  mv \$s/.ironlog-index.html.new \$s/ironlog/index.html
  echo \"\$bak \$(md5sum \$s/ironlog/index.html | cut -d' ' -f1)\"")
read -r backup ondisk <<< "$remote"
echo "Backup: ~/$backup"

served=$(served_hash)
echo "on disk: $ondisk"
echo "served:  $served"
if [[ "$ondisk" != "$repo" || "$served" != "$repo" ]]; then
  echo "Checksum mismatch. To roll back:" >&2
  echo "  ssh $HOST 'cp -p ~/$backup ~/$SITES/ironlog/index.html'" >&2
  exit 1
fi
echo "Deployed $(git rev-parse --short HEAD). Served page matches the repo."
