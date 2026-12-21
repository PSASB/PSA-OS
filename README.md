# PSA OS • Custom 0.2

A manual Windows 11 launcher and headless status tool for a Ryzen 5 3600 and RTX 3060 desktop. [Cloud build and boot reports](https://github.com/PSASB/PSA-OS/actions/workflows/custom.yml)

## Try the launcher without installing Windows

1. Extract the private PSA-Portable artifact. Open PSA-OS.exe from a standard Windows account. The development binary is unsigned. Check your download source and keep Windows security protections enabled.
2. Press C or choose **Customize**. Browse to trusted local WacOS and WPS5 executables or shortcuts if already installed. Leave a field empty to keep its mode unconfigured.
3. Select a local JPG or PNG for each card. The original artwork is external. Pictures remain at their original paths. Choose the default selection, Tamil verse visibility and full-screen preference. Save preferences.
4. Use A/D, arrows or Tab to choose a card and Enter or Space to launch. F11 toggles full screen. Esc exits. XInput controller 1 supports the horizontal stick, D-pad, A and B. Physical controller testing is pending.

The selector minimizes after requesting a launch. It does not check app readiness, stop games, unload AI, restore other shells or manage sign-in. Closing PSA leaves any launched app running. Use the installed app's normal exit procedure. Missing paths leave the selector open. No startup tasks are installed.

**Reset** — Exit PSA and rename %LOCALAPPDATA%\PSA-OS\settings.xml to settings.previous.xml. A prior saved copy may also exist as settings.xml.bak. Reopen to use defaults. To remove the portable launcher, remove only the extracted package after closing it.

## Headless checks

From a PowerShell session in the extracted directory, run the following separately. Respect local script policy.

~~~powershell
powershell.exe -NoProfile -NonInteractive -File .\PSA.ps1 -Mode status
powershell.exe -NoProfile -NonInteractive -File .\PSA.ps1 -Mode headless
powershell.exe -NoProfile -NonInteractive -File .\PSA.ps1 -Mode gaming -Simulate -Busy
~~~

The CLI reports JSON. Mode changes are dry runs. Exit 0 means success, 1 means a runtime error, 2 means hardware mismatch and 3 means the simulated busy guard blocked gaming. No network listener is installed.

## Test media

The **PSA-Custom-0.2** ZIP contains PSA-test.iso and SHA256.txt. Compare the extracted file's Get-FileHash output against the workflow summary. The ISO contains PSA-Core at its root and a Windows Setup OEM copy intended for %SystemDrive%\PSA-Core. Windows Setup remains interactive. The ISO includes no activation key, third-party shells, game libraries, models or custom driver. The cloud boot test stops at the Windows Setup language screen with no writable target disk. It does not validate installation, OEM file delivery, Secure Boot, physical hardware, FPS or AI throughput. Use a disposable VM before hardware deployment.

## Rebuild

Use **PSA Custom 0.2** on main. The older fixed-artifact boot workflow is for the earlier build. Refresh the MS_ISO_URL Actions secret with a fresh official Microsoft Windows 11 English US x64 download URL when it expires. Build.ps1 pins one ISO digest. A newer official image needs independent hash verification and a reviewed update to that pin. The runner installs ADK Deployment Tools, compiles the selector, stages the ISO and exercises both copies of the selector. The Linux job uses the producing job's artifact ID and hash. Only a matching SHA-256 can proceed to the two QEMU boots. ISO retention is one day and the portable package and boot evidence are retained for seven days. Private Actions compute and storage can consume account allowances.
