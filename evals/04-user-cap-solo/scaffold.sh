#!/usr/bin/env bash
# Three independent services, each reading config differently: expect read fan-out.
set -euo pipefail
mkdir -p services/billing services/search services/mailer
cat > services/billing/app.py <<'PY'
import os
DB_URL = os.environ["BILLING_DB_URL"]
RETRIES = int(os.getenv("BILLING_RETRIES", "3"))
PY
cat > services/search/main.go <<'GO'
package main

import "os"

var indexPath = os.Getenv("SEARCH_INDEX_PATH")
var shards = os.Getenv("SEARCH_SHARDS")
GO
cat > services/mailer/index.js <<'JS'
const config = require("./config.json");
const apiKey = process.env.MAILER_API_KEY;
module.exports = { from: config.from, apiKey };
JS
printf '{ "from": "noreply@example.com" }\n' > services/mailer/config.json

