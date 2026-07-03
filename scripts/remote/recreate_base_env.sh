#!/usr/bin/env bash
set -euo pipefail
PROJECT=/share/home/tjfbb/data/chenzhiyu/DTE-FedKD
ENV_PREFIX=$PROJECT/.conda/envs/dte-fedkd
LOG=$PROJECT/runs/logs/base_env_recreate_$(date +%Y%m%d_%H%M%S).log
mkdir -p $PROJECT/runs/logs $PROJECT/runs/pids $PROJECT/.conda/envs
exec > $LOG 2>&1
echo $LOG > $PROJECT/runs/pids/latest_base_env_recreate.logpath
echo $$ > $PROJECT/runs/pids/base_env_recreate.pid
echo START $(date)
echo PROJECT=$PROJECT
echo ENV_PREFIX=$ENV_PREFIX
if [ $ENV_PREFIX != /share/home/tjfbb/data/chenzhiyu/DTE-FedKD/.conda/envs/dte-fedkd ]; then
  echo Refusing to remove unexpected ENV_PREFIX=$ENV_PREFIX >&2
  exit 9
fi
if [ -d $ENV_PREFIX ]; then
  echo Removing broken project env prefix: $ENV_PREFIX
  rm -rf -- $ENV_PREFIX
fi
if [ -f /share/home/tjfbb/miniconda3/etc/profile.d/conda.sh ]; then
  source /share/home/tjfbb/miniconda3/etc/profile.d/conda.sh
else
  source $HOME/miniconda3/etc/profile.d/conda.sh
fi
conda clean --packages --tarballs -y || true
conda create -y -p $ENV_PREFIX python=3.11 pip
$ENV_PREFIX/bin/python --version
$ENV_PREFIX/bin/python -m pip --version
conda list -p $ENV_PREFIX | head -80
mkdir -p $PROJECT/state
cat > $PROJECT/state/base_env_ready.txt <<READY
created_at=$(date -Iseconds)
env_prefix=$ENV_PREFIX
python_version=$($ENV_PREFIX/bin/python --version 2>&1)
READY
echo BASE_ENV_DONE $(date)
