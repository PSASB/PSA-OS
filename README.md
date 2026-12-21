# PSA OS • Custom 0.3

A Windows 11 Pro experiment for Ryzen 5 3600 and RTX 3060 12 GB. [Image builds](https://github.com/PSASB/PSA-OS/actions/workflows/custom.yml) · [Full guest tests](https://github.com/PSASB/PSA-OS/actions/workflows/install.yml)

## Start safely

Open the extracted PSA-Portable package and run PSA-OS.exe to preview the selector. The development build is unsigned. C opens Customize. Choose local JPG or PNG card art, a trusted executable or shortcut for each mode, the Tamil verse, default selection and full-screen preference. A/D or arrows select. Enter opens. F11 toggles full screen. XInput player one supports left/right, A and B. Physical controller testing is pending.

Esc or Windows exits the selector. Ctrl+Alt+Home requests normal WacOS shutdown or minimizes WPS5 and brings back PSA. A game may continue running. Save work and quit games before changing modes. PSA never force-closes a game. Automatic return detection requires direct EXE paths. If the hotkey is unavailable use Alt+Tab. Use Task Manager → Run new task → explorer.exe for desktop recovery if needed.

## Full environment • test account only

The ISO includes the PSA files under PSA-Core and an OEM copy for the installed Windows drive. The image has no user passwords, disk partitioning automation, driver modifications, model weights or activation keys. It requires a separately licensed Windows installation. Installing Windows can erase data. The boot test alone does not validate desktop installation.

Run Set up PSA OS.cmd from the installed PSA-Core folder on a fresh disposable account after reviewing Connect-Shells.ps1. The online setup requires Internet, verifies exact package hashes and requests confirmation. It installs [WacOS build 69](https://github.com/smartworldarafath/WacOS/releases/tag/build-69) in complete mode, uses [WPS5 portable 1.1.7](https://github.com/angelvc25/WPS5/releases/tag/v1.1.7) and writes both paths into the per-user selector settings. WacOS modifies user shell integration. Its own installer can change Finder associations and desktop appearance. Existing shell installs are deliberately left alone. The third-party packages are fetched directly for personal use. Never redistribute or mirror them.

The optional PSA Startup shortcut starts the selector after Windows authentication. The physical installer does not turn on automatic authentication. Only the offline lab guest uses a random temporary password for setup and restart checks. A transient Windows welcome screen may still appear. The login template belongs only on disposable blank virtual media.

**Undo** — Remove PSA OS.lnk from shell:startup. Exit WacOS normally and use its own uninstaller and installation log in %LOCALAPPDATA%\Programs\WacOS to restore affected settings. Close WPS5 and retain any profiles before removing the portable folder. Exit PSA and rename %LOCALAPPDATA%\PSA-OS\settings.xml to reset preferences. The selector itself leaves Explorer installed.

## Measure before tuning

Use a PowerShell session in PSA-Core. Respect local execution policy. Run one test at a time. Examples assume tools you already have. Replace the paths with your own.

~~~powershell
.\PSA.ps1 -Mode status
.\Performance.ps1 -Mode Status
.\Performance.ps1 -Mode Gaming -Seconds 90
.\Performance.ps1 -Mode Benchmark -PresentMon 'C:\Tools\PresentMon.exe' -Game 'Game.exe'
.\Performance.ps1 -Mode Benchmark -PresentMon 'C:\Tools\PresentMon.exe' -Game 'Game.exe' -HighPerformance
.\Performance.ps1 -Mode AI -LlamaBench 'C:\Tools\llama-bench.exe' -Model 'C:\Models\Heretic.gguf'
.\Performance.ps1 -Mode Restore
~~~

The headless CLI returns JSON. Simulated switches do not operate the real shells. Gaming mode samples NVIDIA telemetry and asks before stopping a managed model. Confirm all work is idle. For actual frame metrics, use the PresentMon CLI with the same warmed game scene, settings and cap for all three runs. Reports use the most sampled swap chain, mean throughput, reciprocal mean of the slowest 1% of frame times and p99 frame time. Frame statistics refer to application presentation intervals. AI tests use llama-bench with 512 prompt and 256 generation tokens, three repetitions. These are throughput tests, not quality tests. Keep output in %LOCALAPPDATA%\PSA-OS and compare like for like. The optional High Performance trial restores the previous plan on normal exit. Use Restore after interruption. No automatic overclocking, service disabling or global driver edits.

## Cloud verification

The Custom job compiles, renders a preview, creates media and runs diskless BIOS and UEFI smoke tests. The separate install workflow requires Windows license confirmation. Check its source ISO ID, hash and exact commit before relying on results. The private ISO expires after one day. Portable files and boot evidence last seven days. Full guest evidence lasts three days. A fresh MS_ISO_URL secret may be needed for a rebuild. Use only official Microsoft English US x64 media matching Build.ps1. GitHub private minutes and artifact usage count toward account allowances.
