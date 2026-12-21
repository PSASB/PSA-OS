# Twilight build record

Last checked 21 December 2026 UTC. Follow the linked runs for newer results.

| Milestone | Evidence | Outcome |
| --- | --- | --- |
| Original Twilight 0.4 | [Backup](RECOVERY.md) | Preserved in five verified parts and a checksum file |
| Selector and shell lifecycle | [Guest run 50862940197](https://github.com/PSASB/PSA-OS/actions/runs/50862940197) · [Tested source](https://github.com/PSASB/PSA-OS/commit/2afc6f355646c2cb31d8e19e6a06f5aa9c4857b9) | Passed complete switch sequence with first-sign-in patch |
| Integration | [Main source](https://github.com/PSASB/PSA-OS/commit/5ee635b3710e5128cdc7348b6f0a539f703e7123) | Same selector, optional Explorer compatibility |
| Standard remaster | [Run 50902152947](https://github.com/PSASB/PSA-OS/actions/runs/50902152947) | [Stored and verified](https://github.com/PSASB/PSA-OS/releases/tag/untagged-08a8b1edd7b7e99f71c7) · Passed [direct VM run](https://github.com/PSASB/PSA-OS/actions/runs/50910091516) |
| Compressed Pro candidate | [Run 50927980979](https://github.com/PSASB/PSA-OS/actions/runs/50905521921) | Previous 105-minute run stopped at 95% export. Retry underway. Draft 491896669. Direct ISO installation pending |

## Verified packages

| Private file | Bytes | SHA-256 |
| --- | ---: | --- |
| [Twilight Desktop ZIP](https://github.com/PSASB/PSA-OS/releases/tag/untagged-d633ee0f3abcac869c8a) | 5,373,184 | `a785474726e421ab38ad7e187d44eb6aa36ed8d3e1156b215876e82c34f4207e` |
| Standard 0.4.1 ISO, joined | 9,034,588,160 | `cb129339523e86cc403711551f1b48cfa939d58f3ed96c76f237d20ba6d1694f` |

[Desktop build](https://github.com/PSASB/PSA-OS/actions/runs/50911189500) verified the preview, ZIP contents and server digest. The standalone ZIP contains its build-time README. Use the current root README for standalone setup instructions.

## Experimental GPU integration

[Separate branch](https://github.com/PSASB/PSA-OS/tree/experimental/gpu-unlock) · [Linux compile](https://github.com/PSASB/PSA-OS/actions/runs/50922457047) · [Windows checks](https://github.com/PSASB/PSA-OS/actions/runs/50922639733)

Zagitta/gpu-unlock is pinned as the upstream Linux submodule. The separate impacifist/Windows-GPU-UNLOCK submodule provides the Windows utility. The optional WorkstationGPU.ps1 wrapper resolves the Windows entry point. Windows CI checked parsing, hardware inventory status and 18 fixture tests. No actual firmware, boot deployment, GUI session or RTX 3060 unlock was tested. These tools are outside the 0.4.1 images.

## Next action

Inspect the compressed candidate's last step. If it failed, identify the first failing log line. If it passed, verify the draft assets and ISO hash, then test that exact ISO without replacing PSA-Core in the guest. Preserve the previous successful test as a baseline. The current remaster workflow uses RestoreMedia.py to recover draft 491874585. For a new build choose an empty private destination before running SaveMedia.py.

## Limits

The Gaming screenshot shows the Windows Firewall prompt. Guest checks measured responsive windows and mode transitions. They did not play a game, benchmark an AI model or exercise a real NVIDIA GPU. Physical sign-in is unchanged. Delivery is via private GitHub drafts only. No Google Drive copy.

The repository is private. An AI needs authorized repository access to read the handoff and Actions logs. Start at [AGENTS.md](../AGENTS.md).