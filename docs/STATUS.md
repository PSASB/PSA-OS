# Twilight build record

Last checked 21 December 2026 UTC. Follow the linked runs for newer results.

| Milestone | Evidence | Outcome |
| --- | --- | --- |
| Original Twilight 0.4 | [Backup](RECOVERY.md) | Preserved in five verified parts and a checksum file |
| Selector and shell lifecycle | [Guest run 50862940197](https://github.com/PSASB/PSA-OS/actions/runs/50862940197) · [Tested source](https://github.com/PSASB/PSA-OS/commit/2afc6f355646c2cb31d8e19e6a06f5aa9c4857b9) | Passed complete switch sequence with first-sign-in patch |
| Integration | [Main source](https://github.com/PSASB/PSA-OS/commit/5ee635b3710e5128cdc7348b6f0a539f703e7123) | Same selector, optional Explorer compatibility |
| Standard remaster | [Run 50902152947](https://github.com/PSASB/PSA-OS/actions/runs/50902152947) | Check packaging and upload separately. Draft 491875750 |
| Compressed Pro candidate | [Run 50905521921](https://github.com/PSASB/PSA-OS/actions/runs/50905521921) | Priority build. Draft 491896669. Direct ISO installation pending |

## Next action

Inspect the compressed candidate's last step. If it failed, identify the first failing log line. If it passed, verify the draft assets and ISO hash, then test that exact ISO without replacing PSA-Core in the guest. Preserve the previous successful test as a baseline. The original remaster workflow references the expiring artifact. Check the recovery source before rerunning.

## Limits

The Gaming screenshot shows the Windows Firewall prompt. Guest checks measured responsive windows and mode transitions. They did not play a game, benchmark an AI model or exercise a real NVIDIA GPU. Physical sign-in is unchanged. Google Drive delivery is unconfirmed.

The repository is private. An AI needs authorized repository access to read the handoff and Actions logs. Start at [AGENTS.md](../AGENTS.md).