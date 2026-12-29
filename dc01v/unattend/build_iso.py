#!/usr/bin/env python3
"""Build unattend.iso: answer file, setup script and VirtIO drivers.

Usage: python3 build_iso.py /path/to/virtio-win.iso
"""
import subprocess
import sys
import tempfile
from pathlib import Path
from xml.sax.saxutils import escape

HERE = Path(__file__).resolve().parent
PUBLIC_KEY = Path.home() / ".ssh" / "ansible_homelab.pub"
FROM_VIRTIO = {
    "/vioscsi/2k25/amd64": "drivers/vioscsi",
    "/NetKVM/2k25/amd64": "drivers/netkvm",
    "/virtio-win-guest-tools.exe": "virtio-win-guest-tools.exe",
}


def admin_password() -> str:
    for line in (HERE.parent / ".env").read_text().splitlines():
        name, _, value = line.partition("=")
        if name.strip() == "ADMIN_PASSWORD" and value:
            return value
    sys.exit("Set ADMIN_PASSWORD=... in dc01v/.env (no quotes)")


def render(name: str, token: str, value: str) -> str:
    return (HERE / name).read_text().replace(token, value)


def main() -> None:
    if len(sys.argv) != 2 or not Path(sys.argv[1]).is_file():
        sys.exit(__doc__)
    virtio = sys.argv[1]
    password = admin_password()
    key = PUBLIC_KEY.read_text().strip().replace("'", "''")

    out = HERE / "build" / "unattend.iso"
    out.parent.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        stage = Path(tmp)
        (stage / "autounattend.xml").write_text(
            render("autounattend.xml.tmpl", "@@ADMIN_PASSWORD@@", escape(password)))
        (stage / "setup.ps1").write_text(
            render("setup.ps1.tmpl", "@@SSH_PUBLIC_KEY@@", key))
        for source, target in FROM_VIRTIO.items():
            destination = stage / target
            destination.parent.mkdir(parents=True, exist_ok=True)
            subprocess.run(["xorriso", "-osirrox", "on", "-indev", virtio,
                            "-extract", source, str(destination)], check=True)
        # files extracted from an ISO are read-only; allow cleanup
        subprocess.run(["chmod", "-R", "u+w", tmp], check=True)
        subprocess.run(["xorriso", "-as", "mkisofs", "-J", "-r", "-V", "UNATTEND",
                        "-o", str(out), tmp], check=True)
    print(f"Built {out} (contains the admin password: delete after install)")


if __name__ == "__main__":
    main()
