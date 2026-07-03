#!/usr/bin/env bash
set -euo pipefail
PROJECT=/share/home/tjfbb/data/chenzhiyu/DTE-FedKD
ENV_PREFIX=$PROJECT/.conda/envs/dte-fedkd
LOG=$PROJECT/runs/logs/install_resolved_deps_$(date +%Y%m%d_%H%M%S).log
mkdir -p $PROJECT/runs/logs $PROJECT/runs/pids $PROJECT/results/system $PROJECT/configs $PROJECT/requirements
exec > $LOG 2>&1
echo $LOG > $PROJECT/runs/pids/latest_install_resolved_deps.logpath
echo $$ > $PROJECT/runs/pids/install_resolved_deps.pid
echo START $(date)
echo PROJECT=$PROJECT
echo ENV_PREFIX=$ENV_PREFIX
$ENV_PREFIX/bin/python --version
$ENV_PREFIX/bin/python -m pip --version
$ENV_PREFIX/bin/python -m pip install --upgrade pip setuptools wheel
$ENV_PREFIX/bin/python -m pip install torch==2.6.0 --index-url https://download.pytorch.org/whl/cu124
$ENV_PREFIX/bin/python -m pip install -r $PROJECT/requirements/dte-fedkd.resolved.in
set +e
$ENV_PREFIX/bin/python -m pip check > $PROJECT/results/system/pip_check.txt 2>&1
PIP_CHECK_RC=$?
set -e
if [ -f /share/home/tjfbb/miniconda3/etc/profile.d/conda.sh ]; then
  source /share/home/tjfbb/miniconda3/etc/profile.d/conda.sh
else
  source $HOME/miniconda3/etc/profile.d/conda.sh
fi
conda env export -p $ENV_PREFIX --no-builds > $PROJECT/configs/environment.lock.yml
conda list -p $ENV_PREFIX --explicit > $PROJECT/configs/conda-linux-64-explicit.txt
$ENV_PREFIX/bin/python -m pip freeze --all > $PROJECT/requirements/dte-fedkd.freeze.txt
$ENV_PREFIX/bin/python -m torch.utils.collect_env > $PROJECT/results/system/torch_collect_env.txt 2>&1 || true
PIP_CHECK_RC=$PIP_CHECK_RC $ENV_PREFIX/bin/python - <<'PY' > /share/home/tjfbb/data/chenzhiyu/DTE-FedKD/results/system/environment_manifest.json
import importlib.metadata as md
import json
import os
import platform
import subprocess
from datetime import datetime, timezone

project = /share/home/tjfbb/data/chenzhiyu/DTE-FedKD
packages = [
    torch, transformers, peft, trl, accelerate, datasets,
    deepspeed, vllm, bitsandbytes, sentence-transformers,
]
versions = {}
for pkg in packages:
    try:
        versions[pkg] = md.version(pkg)
    except md.PackageNotFoundError:
        versions[pkg] = None

def run(cmd):
    try:
        return subprocess.check_output(cmd, text=True, stderr=subprocess.STDOUT).strip()
    except Exception as exc:
        return fERROR: {exc}

manifest = {
    created_at_utc: datetime.now(timezone.utc).isoformat(),
    project: project,
    env_prefix: f{project}/.conda/envs/dte-fedkd,
    python: platform.python_version(),
    platform: platform.platform(),
    hostname: platform.node(),
    package_resolution: server-compatible resolved stack; guide pins retained separately,
    packages: versions,
    pip_check_exit_code: int(os.environ.get(PIP_CHECK_RC, -1)),
    conda_version: run([conda, --version]),
    nvidia_smi: run([bash, -lc, nvidia-smi --query-gpu=index,name,memory.total --format=csv 2>/dev/null || true]),
}
print(json.dumps(manifest, ensure_ascii=False, indent=2))
PY
cat > $PROJECT/state/env_locked_ready.txt <<READY
created_at=$(date -Iseconds)
env_prefix=$ENV_PREFIX
python_version=$($ENV_PREFIX/bin/python --version 2>&1)
pip_check_rc=$PIP_CHECK_RC
resolution=server-compatible resolved stack
READY
if [ $PIP_CHECK_RC -ne 0 ]; then
  echo WARNING pip_check_failed rc=$PIP_CHECK_RC
  cat $PROJECT/results/system/pip_check.txt
else
  echo PIP_CHECK_OK
fi
echo ENV_LOCK_DONE $(date)
