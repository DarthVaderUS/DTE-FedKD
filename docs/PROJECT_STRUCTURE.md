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
