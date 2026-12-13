#!/usr/bin/env bash
# Fetches the Petstore demo app, builds its front end and serves it on http://localhost:3000
#
# The app (github.com/ace-study-group/assignment-qa) was built for Node 6 with Grunt and PhantomJS,
# which no longer install. This script bundles the same front-end code with current Browserify and
# serves it with json-server 0.17, using the app's own routes and data file.
#
# Usage: app/start-petstore.sh          (PORT=3001 app/start-petstore.sh for another port)
set -euo pipefail
cd "$(dirname "$0")"

APP_REPO="https://github.com/ace-study-group/assignment-qa.git"
APP_COMMIT="ad6f359eb06e5e565220bde704de593c24372a85"   # pinned so test runs are repeatable

if [ ! -d petstore/.git ]; then
  git clone --quiet "$APP_REPO" petstore
fi
git -C petstore checkout --quiet "$APP_COMMIT"

if [ -f package-lock.json ]; then
  npm ci --no-audit --no-fund
else
  npm install --no-audit --no-fund
fi

mkdir -p petstore/src/client/dist
npx browserify -t hbsfy petstore/src/client/app/app.js -o petstore/src/client/dist/app.js
cp node_modules/bootstrap/dist/css/bootstrap.min.css petstore/src/client/dist/

# Start each run from the app's original data. json-server writes changes to this copy.
cp petstore/src/server/db.json db.json

exec npx json-server --watch db.json \
  --routes petstore/src/server/routes.json \
  --static petstore/src/client \
  --port "${PORT:-3000}"
