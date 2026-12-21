"""Recover the original Twilight ZIP from the private draft on the cloud runner."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess

ROOT = "repos/PSASB/PSA-OS"
EXPECTED = "5d70a1ddb0bebe812b71517687e662f75d342aa9349a440a27a74b327a809c04"

def api(path):
    return json.loads(subprocess.check_output(["gh", "api", ROOT + path]))

def main():
    if os.environ.get("RUNNER_ENVIRONMENT") != "github-hosted" or not api("")["private"]:
        raise RuntimeError("Private hosted recovery only")
    release = api("/releases/491874585")
    if not release["draft"] or release["tag_name"] != "twilight-0.4-backup":
        raise RuntimeError("Unexpected backup")
    assets = {a["name"]: a for a in release["assets"]}
    target = Path(os.environ["RUNNER_TEMP"]) / "original.zip"
    with target.open("xb") as output:
        for i in range(1, 6):
            name = f"Twilight-0.4.zip.{i:03d}"
            part = target.with_name(name)
            asset = assets[name]
            url = f"https://api.github.com/{ROOT}/releases/assets/{asset['id']}"
            print("Restoring", name, flush=True)
            rc = subprocess.call(["curl.exe", "-fsSL", "--retry", "4", "-H",
                                  "Authorization: Bearer " + os.environ["GH_TOKEN"],
                                  "-H", "Accept: application/octet-stream", url, "-o", str(part)])
            if rc:
                raise RuntimeError(f"Transfer failed for {name}")
            with part.open("rb") as reader:
                if "sha256:" + hashlib.file_digest(reader, "sha256").hexdigest() != asset["digest"]:
                    raise RuntimeError(f"Bad digest for {name}")
                reader.seek(0)
                shutil.copyfileobj(reader, output, 8 * 1024 * 1024)
            part.unlink()
    with target.open("rb") as reader:
        if hashlib.file_digest(reader, "sha256").hexdigest() != EXPECTED:
            raise RuntimeError("Backup did not match pinned original")

if __name__ == "__main__":
    main()