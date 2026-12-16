#!/usr/bin/env bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title BOSS BK ZK Stack
# @raycast.mode silent
#
# Optional parameters:
# @raycast.packageName Temporal
# @raycast.argument1 { "type": "text", "placeholder": "cell (blank = last)", "optional": true }

. "$(dirname "${BASH_SOURCE[0]}")/common.sh"

# Reads TEMPORAL_OPS_NAMESPACE from ~/.env
if [ -f "$HOME/.env" ]; then . "$HOME/.env"; fi

use_cell "$1"

open_grafana "https://${GRAFANA_HOST}/d/9V7duAXVk/boss-bk-zk-stack?orgId=1&from=now-1h&to=now&timezone=utc&var-datasource=${PROM_DS}&var-cluster=${CELL}&var-percentile=0.99&var-namespace=\$__all"
