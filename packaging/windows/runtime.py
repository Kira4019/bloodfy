"""Build MSVC import libraries and copy the Windows DLL dependency tree."""

import argparse
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

LIBRARIES = {
    "gtk-4": "libgtk-4-1.dll",
    "gobject-2.0": "libgobject-2.0-0.dll",
    "glib-2.0": "libglib-2.0-0.dll",
    "gio-2.0": "libgio-2.0-0.dll",
    "gdk_pixbuf-2.0": "libgdk_pixbuf-2.0-0.dll",
    "cairo": "libcairo-2.dll",
    "pango-1.0": "libpango-1.0-0.dll",
    "mpv": "libmpv-2.dll",
    "tag_c": "libtag_c-2.dll",
    "crypto": "libcrypto-4-x64.dll",
}


def inspect(binary, option):
    return subprocess.check_output(["llvm-readobj", option, str(binary)], text=True)


def build_import_libraries(binaries, output):
    output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as temp:
        definition = Path(temp) / "exports.def"
        for name, dll in LIBRARIES.items():
            exports = re.findall(r"^  Name: (\S+)$", inspect(binaries / dll, "--coff-exports"), re.M)
            if not exports:
                raise ValueError(f"No named exports found in {dll}")
            definition.write_text(f"LIBRARY {dll}\nEXPORTS\n" + "\n".join(exports) + "\n")
            subprocess.run([
                "llvm-dlltool", "-m", "i386:x86-64", "-d", definition,
                "-l", output / f"{name}.lib",
            ], check=True)


def copy_runtime(binaries, output):
    available = {dll.name.lower(): dll for dll in binaries.glob("*.dll")}
    pending = list(output.glob("*.exe"))
    copied = set()
    while pending:
        imports = re.findall(r"^  Name: (\S+)$", inspect(pending.pop(), "--coff-imports"), re.M)
        for name in imports:
            name = name.lower()
            if name in copied or name not in available:
                continue  # Windows supplies its system DLLs.
            copied.add(name)
            dll = available[name]
            shutil.copy2(dll, output)
            pending.append(output / dll.name)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("operation", choices=["link", "bundle"])
    parser.add_argument("msys_bin", type=Path)
    parser.add_argument("output", type=Path)
    options = parser.parse_args()
    actions = {"link": build_import_libraries, "bundle": copy_runtime}
    actions[options.operation](options.msys_bin, options.output)
