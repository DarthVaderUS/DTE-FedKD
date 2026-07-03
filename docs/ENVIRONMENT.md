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

## Version Resolution Note

The implementation guide listed `torch==2.6.0` and `vllm==0.7.2` as a reference baseline. On this server, `vllm==0.7.2` attempts to install `torch==2.5.1`, which conflicts with the required `torch==2.6.0` baseline. The locked project environment therefore uses the server-compatible resolved stack in `requirements/dte-fedkd.resolved.in`, anchored on:

```text
torch==2.6.0+cu124
vllm==0.8.3
```

The original guide pins are kept in `requirements/dte-fedkd.in` for traceability.
