#!/usr/bin/env bash
set -euo pipefail

PROJECT=/share/home/tjfbb/data/chenzhiyu/DTE-FedKD
ENV_PREFIX=$PROJECT/.conda/envs/dte-fedkd
RUN_ID=env_setup_$(date +%Y%m%d_%H%M%S)
PID_FILE=$PROJECT/runs/pids/${RUN_ID}.pid
CMD_FILE=$PROJECT/runs/pids/${RUN_ID}.cmd

mkdir -p \
  $PROJECT/configs \
  $PROJECT/configs/experiments \
  $PROJECT/configs/proxy \
  $PROJECT/configs/distill \
  $PROJECT/configs/client \
  $PROJECT/configs/federated \
  $PROJECT/configs/privacy \
  $PROJECT/data \
  $PROJECT/data/mock \
  $PROJECT/data/splits \
  $PROJECT/src \
  $PROJECT/src/dte_fedkd \
  $PROJECT/scripts \
  $PROJECT/scripts/remote \
  $PROJECT/tests \
  $PROJECT/tests/unit \
  $PROJECT/tests/integration \
  $PROJECT/runs/logs \
  $PROJECT/runs/pids \
  $PROJECT/results \
  $PROJECT/results/raw \
  $PROJECT/results/metrics \
  $PROJECT/results/privacy \
  $PROJECT/results/communication \
  $PROJECT/results/system \
  $PROJECT/results/federated \
  $PROJECT/results/proxy \
  $PROJECT/results/experts \
  $PROJECT/results/reports \
  $PROJECT/checkpoints \
  $PROJECT/cache/proxy \
  $PROJECT/cache/distill \
  $PROJECT/state/rounds \
  $PROJECT/privacy \
  $PROJECT/reports \
  $PROJECT/docs \
  $PROJECT/requirements \
  $PROJECT/.conda/envs

find $PROJECT -type d \( \
  -path $PROJECT/.conda -o \
  -path $PROJECT/.conda/envs -o \
  -path $ENV_PREFIX \
\) -prune -o -type d -exec sh -c 'touch $1/.gitkeep' _ {} \;

echo $$ > $PID_FILE
printf '%s\n' bash $PROJECT/scripts/remote/setup_project_env.sh > $CMD_FILE

cat > $PROJECT/requirements/dte-fedkd.in <<'REQ'
transformers==4.48.3
peft==0.14.0
trl==0.14.0
accelerate==1.3.0
datasets==3.2.0
deepspeed==0.16.3
vllm==0.7.2
bitsandbytes==0.45.2
sentence-transformers==3.4.1
REQ

cat > $PROJECT/configs/environment.yml <<'YAML'
name: dte-fedkd
channels:
  - defaults
dependencies:
  - python=3.11
  - pip
YAML

cat > $PROJECT/docs/ENVIRONMENT.md <<'MD'
# DTE-FedKD Environment

Project env prefix:

```text
/share/home/tjfbb/data/chenzhiyu/DTE-FedKD/.conda/envs/dte-fedkd
```

Creation policy:

1. Python is pinned to 3.11.
2. PyTorch is installed as `torch==2.6.0` from the CUDA 12.4 PyTorch wheel index.
3. DTE-FedKD package versions follow `requirements/dte-fedkd.in`.
4. Frozen outputs are written to:
   - `configs/environment.lock.yml`
   - `configs/conda-linux-64-explicit.txt`
   - `requirements/dte-fedkd.freeze.txt`
   - `results/system/environment_manifest.json`
   - `results/system/pip_check.txt`

No training or model serving is run by this setup script.
MD

cat > $PROJECT/docs/PROJECT_STRUCTURE.md <<'MD'
# DTE-FedKD Project Structure

- `configs/`: immutable experiment, model, federated, privacy and module configs.
- `data/`: mock data, split metadata and non-sensitive derived data.
- `src/dte_fedkd/`: implementation modules.
- `scripts/remote/`: remote setup and launch scripts.
- `tests/`: unit and integration tests, added module by module.
- `runs/logs/`: long-running setup and experiment logs.
- `runs/pids/`: PID and command records.
- `results/`: metrics, privacy accounting, system logs and reports.
- `checkpoints/`: LoRA adapters, expert catalogs and global checkpoints.
- `cache/proxy/`: proxy teacher candidates, topic dictionaries and DPO preference data.
- `cache/distill/`: distillation teacher response or logits caches.
- `state/rounds/`: round state, manifest and hash records.
- `privacy/`: accountant state and privacy reports.
- `docs/`: ADRs, runbooks and design notes.
MD

if [ -f /share/home/tjfbb/miniconda3/etc/profile.d/conda.sh ]; then
  source /share/home/tjfbb/miniconda3/etc/profile.d/conda.sh
elif [ -f $HOME/miniconda3/etc/profile.d/conda.sh ]; then
  source $HOME/miniconda3/etc/profile.d/conda.sh
else
  echo conda.sh not found >&2
  exit 2
fi

if [ ! -x $ENV_PREFIX/bin/python ]; then
  conda create -y -p $ENV_PREFIX python=3.11 pip
else
  echo Existing env detected: $ENV_PREFIX
fi

conda run -p $ENV_PREFIX python -m pip install --upgrade pip setuptools wheel
conda run -p $ENV_PREFIX python -m pip install torch==2.6.0 --index-url https://download.pytorch.org/whl/cu124
conda run -p $ENV_PREFIX python -m pip install -r $PROJECT/requirements/dte-fedkd.in

set +e
conda run -p $ENV_PREFIX python -m pip check > $PROJECT/results/system/pip_check.txt 2>&1
PIP_CHECK_RC=$?
set -e

conda env export -p $ENV_PREFIX --no-builds > $PROJECT/configs/environment.lock.yml
conda list -p $ENV_PREFIX --explicit > $PROJECT/configs/conda-linux-64-explicit.txt
conda run -p $ENV_PREFIX python -m pip freeze --all > $PROJECT/requirements/dte-fedkd.freeze.txt
conda run -p $ENV_PREFIX python -m torch.utils.collect_env > $PROJECT/results/system/torch_collect_env.txt 2>&1 || true

conda run -p $ENV_PREFIX python - <<'PY' > $PROJECT/results/system/environment_manifest.json
import importlib.metadata as md
import json
import os
import platform
import subprocess
from datetime import datetime, timezone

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

project = /share/home/tjfbb/data/chenzhiyu/DTE-FedKD
manifest = {
    created_at_utc: datetime.now(timezone.utc).isoformat(),
    project: project,
    env_prefix: f{project}/.conda/envs/dte-fedkd,
    python: platform.python_version(),
    platform: platform.platform(),
    hostname: platform.node(),
    packages: versions,
    pip_check_exit_code: int(os.environ.get(PIP_CHECK_RC, -1)),
    conda_version: run([conda, --version]),
    nvidia_smi: run([bash, -lc, nvidia-smi --query-gpu=index,name,memory.total --format=csv 2>/dev/null || true]),
}
print(json.dumps(manifest, ensure_ascii=False, indent=2))
PY

if [ $PIP_CHECK_RC -ne 0 ]; then
  echo WARNING: pip check reported dependency conflicts. See $PROJECT/results/system/pip_check.txt >&2
fi

echo ENV_SETUP_DONE
echo PROJECT=$PROJECT
echo ENV_PREFIX=$ENV_PREFIX
echo PIP_CHECK_RC=$PIP_CHECK_RC
