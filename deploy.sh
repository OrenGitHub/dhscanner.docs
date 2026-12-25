#!/usr/bin/env bash
# Build the mkdocs site and publish it to https://dhscanner.org
#
#   ./deploy.sh          build + upload site/
#   ./deploy.sh nginx    also install nginx/dhscanner.org.conf and reload nginx
#
# Run from WSL (needs ssh + rsync). Override defaults with env vars if needed.
set -euo pipefail

HOST="${DEPLOY_HOST:-root@191.45.16.31}"
KEY="${DEPLOY_KEY:-$HOME/.ssh/hostinger_ed25519}"
WEBROOT=/var/www/dhscanner.org
SSH="ssh -i $KEY -o BatchMode=yes"

cd "$(dirname "$0")"

if command -v mkdocs >/dev/null; then
    mkdocs build --strict
else
    echo "mkdocs not found: deploying the committed site/ as-is (pip install -r requirements.txt to build)" >&2
fi

rsync -az --delete -e "$SSH" site/ "$HOST:$WEBROOT/"
$SSH "$HOST" "chown -R www-data:www-data $WEBROOT"

if [[ "${1:-}" == "nginx" ]]; then
    rsync -az -e "$SSH" nginx/dhscanner.org.conf "$HOST:/etc/nginx/sites-available/dhscanner.org"
    $SSH "$HOST" "ln -sf /etc/nginx/sites-available/dhscanner.org /etc/nginx/sites-enabled/dhscanner.org && nginx -t && systemctl reload nginx"
fi

curl -fsS -o /dev/null -w "https://dhscanner.org/ -> %{http_code}\n" https://dhscanner.org/
