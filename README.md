# DTE-FedKD

This repository tracks the engineering setup for the DTE-FedKD experiment workflow.

Current guardrails:

- Use the local bridge script for Tongji remote commands.
- Keep training, evaluation, and model serving off login nodes.
- Use only `gpu4038:0-3` when GPU work is explicitly started.
- Do not commit credentials, model weights, raw datasets, large logs, or private server documents.

No experiment task is started by this repository initialization.
