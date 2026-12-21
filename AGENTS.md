# Continuing PSA OS development

Read [STATUS](docs/STATUS.md), [RECOVERY](docs/RECOVERY.md) and the latest workflow logs before changing anything. The owner's current instructions take priority over this handoff. Check the run head SHA against main. Do not start a duplicate if a build is active.

## Owner priorities

1. Protect the original Twilight 0.4 backup. Keep all Windows media, build directories and VM disks on private cloud runners. Do not fetch new Microsoft Windows media. Avoid local ISO staging, including for Google Drive.
2. Finish the smaller Windows 11 Pro ISO with the tested selector and verify installation from the exact delivered bytes. Retain a fallback to Windows. Prioritize stability over tuning.
3. Hardware target is Ryzen 5 3600 and RTX 3060. Defer physical driver, AI, controller and game testing until the owner is ready. No activation keys or hardware unlocks.
4. Keep updates short. Give a direct private link, latest observed step and actual blockers. Distinguish the source commit, a live job, a stored image and a passed test.

## Source map

| Area | Source | Change carefully |
| --- | --- | --- |
| Selector | Selector.cs, art/ | WPF input, settings, launcher discovery, hotkeys, controller |
| Shell lifecycle | Connect-Shells.ps1 | Pinned packages, graceful exit, Explorer compatibility, startup |
| Diagnostics | PSA.ps1, Performance.ps1 | JSON simulation, hardware guards, monitoring and rollback |
| Packaging | Build.ps1, Remaster.ps1, SaveMedia.py | Preview compilation, UDF optical boot entries, Windows Pro export and verified release assets |
| Lab | lab/answer.xml.template, .github/workflows/install.yml | Disposable VM only. The baseline test overlays a patch at sign-in. |
| Storage | .github/workflows/preserve.yml, remaster.yml | Private archive checks and remaster jobs |

## Regression checks

- Keep per-session executable path checks. Select the process with an actual main window before background helpers. Flush and verify settings before reboot.
- Preserve graceful WacOS exit, WPS5 minimize and restore, and the normal Windows exit. Avoid killing applications or granting firewall access.
- Verify firmware boot, installation on a blank disposable disk, shell setup, one planned restart, selector startup, Work → Home → Game → Home → Game → Work → Game → Home. Require the guest completion marker and no unplanned restart. Keep firmware and authentication automation off real disks.
- The successful VM used Haswell-noTSX, 2 vCPUs, 4608 MiB RAM and Explorer desktop compatibility. Earlier random reboots also occurred before WacOS installation. The root cause was never isolated. Repeated Shift input opened Sticky Keys and was removed.
- Never use the original install workflow as proof of a remastered image. Verify the exact final SHA-256, disable lab replacement of the embedded files and report the release ID, run link, build SHA, bytes and remaining limitations in STATUS.
- Keep logs free of credentials, signed URLs and temporary passwords. Do not publish the private releases. Do not change visibility or delete a previous backup to resolve space issues.
