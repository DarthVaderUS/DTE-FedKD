from pathlib import Path
import importlib.metadata as md
import json
import platform
import subprocess
from datetime import datetime, timezone

project = Path('/share/home/tjfbb/data/chenzhiyu/DTE-FedKD')
env_prefix = project / '.conda' / 'envs' / 'dte-fedkd'
packages = [
    'torch', 'transformers', 'peft', 'trl', 'accelerate', 'datasets',
    'deepspeed', 'vllm', 'bitsandbytes', 'sentence-transformers',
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
        return f'ERROR: {exc}'

pip_check_path = project / 'results' / 'system' / 'pip_check.txt'
pip_check_text = pip_check_path.read_text(encoding='utf-8').strip() if pip_check_path.exists() else ''
manifest = {
    'created_at_utc': datetime.now(timezone.utc).isoformat(),
    'project': str(project),
    'env_prefix': str(env_prefix),
    'python': run([str(env_prefix / 'bin' / 'python'), '--version']),
    'platform': platform.platform(),
    'hostname': platform.node(),
    'conda_version': run(['conda', '--version']),
    'package_resolution': 'server-compatible resolved stack; guide pins retained separately in requirements/dte-fedkd.in',
    'guide_conflict_note': 'vllm==0.7.2 attempted to install torch==2.5.1, so the locked environment uses vllm==0.8.3 with torch==2.6.0+cu124.',
    'pip_check': pip_check_text,
    'packages': versions,
}
(project / 'results' / 'system').mkdir(parents=True, exist_ok=True)
(project / 'state').mkdir(parents=True, exist_ok=True)
(project / 'results' / 'system' / 'environment_manifest.json').write_text(
    json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8'
)
(project / 'state' / 'env_locked_ready.txt').write_text(
    '\n'.join([
        f"created_at={datetime.now().astimezone().isoformat()}",
        f"env_prefix={env_prefix}",
        f"python_version={manifest['python']}",
        f"pip_check={pip_check_text}",
        'resolution=server-compatible resolved stack',
        '',
    ]),
    encoding='utf-8',
)
print(json.dumps(manifest, ensure_ascii=False, indent=2))