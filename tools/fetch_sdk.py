"""Downloads the Alteruna Multiplayer binaries into addons/alteruna/bin.

The binaries are not committed on main. This takes them from the public release named in SDK_VERSION (or the version
given as argument), so a checkout of main runs in Godot.

    python tools/fetch_sdk.py [version]

Close the Godot editor first; it keeps the libraries open.
"""
import io
import shutil
import sys
import urllib.request
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
URL = "https://github.com/Alteruna/multiplayer-releases/releases/download/v{0}/alteruna-multiplayer-godot-{0}.zip"
BIN = "addons/alteruna/bin/"


def main() -> int:
    version = sys.argv[1] if len(sys.argv) > 1 else (ROOT / "SDK_VERSION").read_text().strip()
    url = URL.format(version)
    print(f"Downloading {url}")
    try:
        with urllib.request.urlopen(url) as response:
            data = response.read()
    except OSError as e:
        print(f"Download failed: {e}", file=sys.stderr)
        return 1

    target = ROOT / BIN
    shutil.rmtree(target, ignore_errors=True)
    with zipfile.ZipFile(io.BytesIO(data)) as archive:
        for name in archive.namelist():
            if name.startswith(BIN) and not name.endswith("/"):
                path = ROOT / name
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(archive.read(name))
                print(f"  {name}")

    print(f"Alteruna Multiplayer {version} binaries are in {BIN}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
