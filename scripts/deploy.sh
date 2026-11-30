#!/usr/bin/env bash
set -euo pipefail

SRC_DIR="${GITHUB_WORKSPACE:-$(pwd)}"
DEPLOY_DIR="${DEPLOY_DIR:-/var/www/staticwebsite}"
RELEASE_ID="${RELEASE_ID:-$(date +%Y%m%d%H%M%S)}"
RELEASES_DIR="$DEPLOY_DIR/releases"
NEW_RELEASE="$RELEASES_DIR/$RELEASE_ID"
KEEP_RELEASES=5

echo "Deploying $RELEASE_ID to $NEW_RELEASE"
mkdir -p "$NEW_RELEASE"

# Copy site files only; leave out repo metadata and CI files
rsync -a \
  --exclude '.git' \
  --exclude '.github' \
  --exclude 'scripts' \
  --exclude 'README.md' \
  "$SRC_DIR"/ "$NEW_RELEASE"/

# Atomic switch: point "current" at the new release
ln -sfn "$NEW_RELEASE" "$DEPLOY_DIR/current.tmp"
mv -Tf "$DEPLOY_DIR/current.tmp" "$DEPLOY_DIR/current"

# Validate and reload nginx
sudo /usr/sbin/nginx -t
sudo /usr/bin/systemctl reload nginx

# Keep only the most recent releases
ls -1dt "$RELEASES_DIR"/*/ | tail -n +$((KEEP_RELEASES + 1)) | xargs -r rm -rf

echo "Deploy complete: $RELEASE_ID"
