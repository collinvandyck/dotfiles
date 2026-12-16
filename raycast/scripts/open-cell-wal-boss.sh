#!/usr/bin/env bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title WAL BOSS
# @raycast.mode silent
#
# Optional parameters:
# @raycast.packageName Temporal
# @raycast.argument1 { "type": "text", "placeholder": "cell (blank = last)", "optional": true }

. "$(dirname "${BASH_SOURCE[0]}")/common.sh"

# Reads TEMPORAL_OPS_NAMESPACE from ~/.env
if [ -f "$HOME/.env" ]; then . "$HOME/.env"; fi

use_cell "$1"

open_grafana "https://${GRAFANA_HOST}/d/Mf43Jsb4k/wal-boss?orgId=1&from=now-1h&to=now&timezone=utc&var-env=${GRAFANA_ENV}&var-cluster=${CELL}&var-datasource=${PROM_DS}&var-namespace=\$__all&var-rate=\$__rate_interval&var-containers=\$__all&var-quantile=0.99&var-pods=\$__all&var-wal_scope=\$__all&write-dtab=by-pod"
