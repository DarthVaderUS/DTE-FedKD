#!/usr/bin/env bash
set -euo pipefail
PROJECT=/share/home/tjfbb/data/chenzhiyu/DTE-FedKD
ENV_PREFIX=$PROJECT/.conda/envs/dte-fedkd
if [ -f /share/home/tjfbb/miniconda3/etc/profile.d/conda.sh ]; then
  source /share/home/tjfbb/miniconda3/etc/profile.d/conda.sh
else
  source $HOME/miniconda3/etc/profile.d/conda.sh
fi
conda create -y -p $ENV_PREFIX python=3.11 pip
