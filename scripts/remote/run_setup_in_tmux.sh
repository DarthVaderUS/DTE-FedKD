#!/usr/bin/env bash
set -euo pipefail
PROJECT=/share/home/tjfbb/data/chenzhiyu/DTE-FedKD
LOG=$PROJECT/runs/logs/env_setup_$(date +%Y%m%d_%H%M%S).log
mkdir -p $PROJECT/runs/logs $PROJECT/runs/pids
echo $LOG > $PROJECT/runs/pids/latest_env_setup.logpath
exec bash $PROJECT/scripts/remote/setup_project_env.sh > $LOG 2>&1
