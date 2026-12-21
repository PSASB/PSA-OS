# Cloud recovery and release procedure

## Verified original

Use the [private 0.4 draft](https://github.com/PSASB/PSA-OS/releases/tag/untagged-a906c59e95ad8b497466) in PSASB/PSA-OS. Its numeric release ID is **491874585**. The [preservation run](https://github.com/PSASB/PSA-OS/actions/runs/50905183815) checked the ZIP and release asset digests. The original Actions artifact **17427300818** expires on 22 December 2026 at 10:02 UTC. Release assets are separate.

| Object | Bytes | SHA-256 |
| --- | ---: | --- |
| Twilight-0.4.zip | 9,034,584,534 | `5d70a1ddb0bebe812b71517687e662f75d342aa9349a440a27a74b327a809c04` |
| PSA-test.iso | 9,034,584,064 | `7bec588c0c425fc9a40e418da0051e7472c2ae5d28b22c95b3d526640b9fe796` |

## Recovery on a private runner

1. Use the repository-scoped Actions token with access to the private draft. Confirm repository privacy, draft status and numeric ID. Use the release assets endpoint with the octet-stream accept header. Never print the token or a signed redirect.
2. Retrieve SHA256SUMS and Twilight-0.4.zip.001 through .005. Check each numbered part and join in order as binary data. The parts together form one ZIP. Verify the ZIP against the pinned hash above, extract PSA-test.iso and verify its own pinned hash.
3. Install only the signed ADK deployment tools and compile Build.ps1 with -Preview. Remaster.ps1 takes the verified local runner ISO as -Source. It stages the existing media, updates both PSA-Core folders, exports Windows 11 Pro, writes BIOS and UEFI boot entries and checks the mounted result. The original full Build.ps1 path expects different input.
4. Store the result in a separate private draft. Check the destination in SaveMedia.py first. Use a new destination for changed bytes. Upload with streaming and check the server-reported digests. Never mix parts from different builds.
5. ISO parts are raw segments. Join in numeric order into one ISO without ZIP extraction. Verify SHA256SUMS and the independently recorded build hash. Never flash a single segment.
6. Test that exact image in an isolated VM. Keep publisher packages and the lab answer file on separate virtual media. Never include lab accounts or disk repartitioning in the distributed image.

## Workflow cautions

The original custom.yml and iso.yml paths are outside this recovery procedure. Inspect triggers before editing workflows. The private Actions artifact quota blocked some separate headless uploads even when CLI checks passed. Check individual step results. Keep the original draft even if Actions storage fills up.

Drive is a separate destination. The connected uploader requires a local path, so use only a separately authorized cloud-to-cloud transfer. Do not make the repository or files public.
