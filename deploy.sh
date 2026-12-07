#!/usr/bin/env bash
set -e

ZINE_VERSION="v0.13.0"

pip install lektor
lektor build -f webpack --output-path /tmp/dist
rm -rf /tmp/dist/.lektor

# Build the 2d2d magazine (https://folyd.com/2d2d) with zine.
echo "Building 2d2d magazine with zine ${ZINE_VERSION}..."
curl -fsSL "https://github.com/zineland/zine/releases/download/${ZINE_VERSION}/zine-x86_64-unknown-linux-gnu.tar.gz" -o /tmp/zine.tar.gz
tar xzf /tmp/zine.tar.gz -C /tmp
# Build from a copy: zine rewrites zine-data.json in its source dir, which
# would leave the work tree dirty and break the gh-pages checkout below.
rm -rf /tmp/2d2d-src && cp -r 2d2d /tmp/2d2d-src
/tmp/zine build /tmp/2d2d-src /tmp/dist/2d2d
# zine doesn't rewrite the built-in RSS <link rel="alternate"> for sub-path sites.
find /tmp/dist/2d2d -name '*.html' -exec sed -i 's|href="/feed.xml"|href="https://folyd.com/2d2d/feed.xml"|g' {} +

echo "Starting deploying..."
BRANCH="gh-pages"
git config --global url."https://".insteadOf git://
git config --global url."https://github.com/".insteadOf git@github.com:

git fetch --all
git checkout ${BRANCH}
git clean -fd
cp -vr /tmp/dist/* .
git config user.name "GitHub Actions"
git config user.email "github-actions-bot@users.noreply.github.com"
git add .
git commit -m "Deploy new version"
git push --force "https://${GITHUB_TOKEN}@github.com/${GITHUB_REPOSITORY}.git" ${BRANCH}

echo "Deploy complete"