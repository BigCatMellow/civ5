"""Build or check Strategic Motion without modifying the game or its settings."""
import argparse
import hashlib
from pathlib import Path
from xml.etree import ElementTree as ET
from zipfile import ZipFile, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "src"
NAME = "Strategic Motion (v 2)"
MANIFEST = "Strategic Motion.modinfo"
ENTRY = "StrategicMotion.xml"
FILES = ("StrategicMotion.lua", ENTRY)


def manifest():
    root = ET.Element("Mod", id="8f655099-8d73-4218-905e-fac91ebf43df", version="2")
    properties = ET.SubElement(root, "Properties")
    for key, value in {
        "Name": "Strategic Motion",
        "Teaser": "Movement and combat in Strategic View",
        "Description": "Unit trails and combat effects. Hold Ctrl+Shift in Strategic View for selected unit status.",
        "Authors": "Codex", "AffectsSavedGames": "0", "SupportsSinglePlayer": "1",
        "SupportsMultiplayer": "0", "SupportsHotSeat": "0", "SupportsMac": "0",
    }.items():
        ET.SubElement(properties, key).text = value
    for section in ("Dependencies", "References", "Blocks"):
        ET.SubElement(root, section)
    files = ET.SubElement(root, "Files")
    for file in FILES:
        digest = hashlib.md5((SRC / file).read_bytes()).hexdigest().upper()
        ET.SubElement(files, "File", {"md5": digest, "import": "0"}).text = file
    entry = ET.SubElement(ET.SubElement(root, "EntryPoints"), "EntryPoint",
                          type="InGameUIAddin", file=ENTRY)
    ET.SubElement(entry, "Name").text = "Strategic Motion"
    ET.SubElement(entry, "Description").text = "Strategic View effects"
    ET.indent(root)
    return ET.tostring(root, encoding="utf-8", xml_declaration=True) + b"\n"


def verify(folder):
    if (folder / MANIFEST).read_bytes() != manifest():
        raise ValueError("Stale manifest. Rebuild with python package.py")
    for name in FILES:
        if (folder / name).read_bytes() != (SRC / name).read_bytes():
            raise ValueError(f"Unexpected file contents in {folder / name}")
    context = ET.parse(folder / ENTRY).getroot()
    ids = {c.get("ID") for c in context.iter()}
    if not {"Status", "Pin", "Readout", "Pool", "Anchor", "Edge", "Gold", "Fire"} <= ids:
        raise ValueError("Missing UI controls")
    if context.find("./Instance[@Name='Spark']/WorldAnchor") is None:
        raise ValueError("Spark instance is missing its anchor")
    print(f"Verified {folder}")


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--check", action="store_true", help="Validate without writing")
    cli.add_argument("--installed", type=Path, help="Also verify an installed mod folder")
    args = cli.parse_args()
    if not args.check:
        (SRC / MANIFEST).write_bytes(manifest())
    verify(SRC)
    if args.installed:
        verify(args.installed)
    if not args.check:
        dest = ROOT / "build" / (NAME + ".zip")
        dest.parent.mkdir(exist_ok=True)
        with ZipFile(dest, "w", ZIP_DEFLATED) as archive:
            for name in (*FILES, MANIFEST):
                archive.write(SRC / name, f"{NAME}/{name}")
        with ZipFile(dest) as archive:
            for name in (*FILES, MANIFEST):
                if archive.read(f"{NAME}/{name}") != (SRC / name).read_bytes():
                    raise ValueError("Archive verification failed")
        print(dest)
