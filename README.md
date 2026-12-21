# PSA OS · Twilight

A private Windows 11 Pro customization project for one Ryzen 5 3600 and GeForce RTX 3060 workstation. Twilight lets you move between a WacOS desktop and a WPS5 gaming interface while keeping Windows available.

[Current build and test record](docs/STATUS.md) · [Cloud recovery](docs/RECOVERY.md) · [Agent handoff](AGENTS.md) · [Actions](https://github.com/PSASB/PSA-OS/actions)

![Twilight selector in the installed Windows VM](docs/VM-Selector.png)

## Try it without a USB

[Twilight Desktop · 5.37 MB ZIP](https://github.com/PSASB/PSA-OS/releases/tag/untagged-d633ee0f3abcac869c8a) · [Build and checksums](docs/STATUS.md)

Extract **Twilight-Desktop.zip** into a permanent folder on an existing Windows installation. View **Selector.png** first. Open **PSA-OS.exe** to try the interactive selector. No Windows reinstall is needed. The ZIP does not include WacOS or WPS5.

Optional shell setup changes the user profile. Review the scripts and make a backup first. In a fresh test account, run `./Connect-Shells.ps1 -ExplorerDesktop` from PowerShell in the extracted folder if permitted by your local execution policy. Keep the folder in place for shortcuts. Setup downloads additional files.

## What works

The [December 21 VM run](https://github.com/PSASB/PSA-OS/actions/runs/50862940197) exercised installation, a planned restart, both launches, return to Home, reopening Gaming and direct switches both ways. It used 0.4 with a first-login patch. Check the [status record](docs/STATUS.md) for separate evidence for rebuilt media.

[Workstation screenshot](docs/VM-Workstation.png) · [Gaming firewall prompt](docs/VM-Gaming-first-launch.png)

## Controls

| Action | Keyboard |
| --- | --- |
| Workstation | Ctrl + Alt + 1 |
| Gaming | Ctrl + Alt + 2 |
| Return to Twilight | Ctrl + Alt + Home |
| Select and open | Left or Right, then Enter |
| Customize card images, launch paths, verse and startup mode | C |
| Toggle fullscreen | F11 |
| Exit selector | Esc |

Save work before switching. Twilight asks WacOS to shut down normally and minimizes WPS5. A game may continue running in the background. A firewall prompt can cover the launcher. The VM did not grant network access.

## Installation boundary

Use licensed Windows media and a backed-up test machine. Windows Setup can erase data. The consumer media leaves Windows authentication intact. Automatic sign-in and unattended partitioning are confined to the disposable lab.

The ISO carries the selector, CLI, performance tools and shell installer. After Windows setup, review **Connect-Shells.ps1** and run **Set up PSA OS.cmd** in **C:\PSA-Core** from a fresh account. The installer asks for confirmation, retrieves hash-pinned publisher packages and offers startup after sign-in. Internet is required for those packages. Full WacOS can change desktop integration and folder associations. The remaster launcher requests Explorer desktop compatibility.

Treat the media as private. Keep Windows images, third-party packages, product keys and tokens out of Git. The selector is unsigned. No GPU firmware patch, custom NVIDIA driver, model weights or automatic performance tuning is included.

## Undo and performance

Remove PSA OS.lnk from shell:startup. Exit WacOS normally and use its own uninstaller and installation log in %LOCALAPPDATA%\Programs\WacOS to restore affected settings. Close WPS5 and retain any profiles before removing the portable folder. Exit PSA and rename %LOCALAPPDATA%\PSA-OS\settings.xml to reset preferences. The selector itself leaves Explorer installed.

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

The headless CLI reports JSON and supports simulation. Simulations cannot prove graphical mode switching. The physical controller, actual game performance, GPU driver behavior and AI throughput remain hardware checks.