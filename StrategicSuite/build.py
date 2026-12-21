"""Assemble independent single-player UI mods. No game assets or dependencies."""
import argparse
import hashlib
import shutil
import subprocess
import uuid
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from xml.etree import ElementTree as ET

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "build"
MODULES = ["Units", "Intelligence", "Empire", "History", "Planning"]


def bundle(name):
    source = ROOT / "src"
    title = "Strategic " + name
    stem = "Strategic" + name
    slug = title + " (v 1)"
    folder = OUT / slug
    folder.mkdir(parents=True, exist_ok=True)
    def read(file):
        path = source / file
        return path.read_text(encoding="utf8") if path.exists() else ""
    lua = "\n".join([read("common.lua"), read(name + ".lua"), read("footer.lua")])
    xml = read("layout.xml").replace("@OFFSET@", str((MODULES.index(name)-2)*98))
    xml = xml.replace("<!--extra-->", read(name + ".xml"))
    context = ET.fromstring(xml)
    for scope in [context, *context.findall("Instance")]:
        ids = [node.get("ID") for child in scope if child.tag!="Instance"
               for node in child.iter() if node.get("ID")]
        if len(set(ids)) != len(ids):
            raise ValueError("Duplicate control name in " + name)
    files = {stem + ".lua": lua.encode(), stem + ".xml": xml.encode()}
    guid = str(uuid.uuid5(uuid.NAMESPACE_URL, "https://github.com/BigCatMellow/civ5/" + stem))
    mod = ET.Element("Mod", id=guid, version="1")
    props = ET.SubElement(mod, "Properties")
    description = read(name + ".lua").splitlines()[0].removeprefix("-- ")
    for key, val in dict(Name=title, Authors="Codex", Description=description,
                         Teaser=description, SupportsSinglePlayer="1", AffectsSavedGames="0",
                         SupportsHotSeat="0", SupportsMultiplayer="0", SupportsMac="0").items():
        ET.SubElement(props, key).text = val
    for section in ("Dependencies", "References", "Blocks"):
        ET.SubElement(mod, section)
    listing = ET.SubElement(mod, "Files")
    for path, data in files.items():
        ET.SubElement(listing, "File", {"md5": hashlib.md5(data).hexdigest().upper(), "import":"0"}).text = path
    entry = ET.SubElement(ET.SubElement(mod, "EntryPoints"), "EntryPoint",
                          type="InGameUIAddin", file=stem+".xml")
    ET.SubElement(entry, "Name").text = title
    ET.SubElement(entry, "Description").text = description
    ET.indent(mod)
    files[title+".modinfo"] = ET.tostring(mod, encoding="utf-8", xml_declaration=True)
    for path, data in files.items():
        (folder / path).write_bytes(data)
    return folder, files


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--test", action="store_true")
    parser.add_argument("--install", type=Path, metavar="MODS")
    args = parser.parse_args()
    builds = [bundle(m) for m in MODULES]
    ids, offsets = set(), set()
    for folder, files in builds:
        manifest = ET.fromstring(next(data for f, data in files.items() if f.endswith(".modinfo")))
        entry = manifest.find("./EntryPoints/EntryPoint")
        if entry.get("type") != "InGameUIAddin":
            raise ValueError(folder)
        layout = ET.fromstring(files[entry.get("file")])
        if Path(entry.get("file")).with_suffix(".lua").name not in files:
            raise ValueError("Missing entry point script")
        ids.add(manifest.get("id"))
        offsets.add(layout.find("./Button[@ID='Toggle']").get("Offset"))
        for node in manifest.findall("./Files/File"):
            if hashlib.md5(files[node.text]).hexdigest().upper() != node.get("md5"):
                raise ValueError(node.text)
    if len(ids) != len(MODULES) or len(offsets) != len(MODULES):
        raise ValueError("Conflicting mod IDs or button positions")
    archive = OUT / "StrategicSuite.zip"
    with ZipFile(archive, "w", ZIP_DEFLATED) as z:
        for folder, files in builds:
            for path, data in files.items():
                z.writestr(folder.name + "/" + path, data)
    with ZipFile(archive) as z:
        for folder, files in builds:
            for path, data in files.items():
                if z.read(folder.name+"/"+path) != data:
                    raise ValueError(path)
    if args.test:
        if shutil.which("lua5.1"):
            subprocess.run(["lua5.1", "tests/test.lua"], cwd=ROOT, check=True)
        else:
            runner = ROOT.parent/"StrategicMotion/tests/Run.cs"
            subprocess.run([r"C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe", "/nologo",
                            "/platform:x86", "/out:"+str(OUT/"tests.exe"), str(runner)], check=True)
            subprocess.run([OUT/"tests.exe"], cwd=ROOT, check=True)
    if args.install:
        target = args.install.resolve(strict=True)
        if target.name.upper() != "MODS" or not target.is_dir():
            raise ValueError("Choose the Civilization 5 MODS folder")
        for folder, files in builds:
            dest = target/folder.name
            if dest.exists() and (dest.resolve()!=dest or
                    any(not (dest/f).is_file() or (dest/f).read_bytes()!=data for f,data in files.items())):
                raise FileExistsError(f"Preserving existing installation at {dest}")
        for folder, files in builds:
            dest = target/folder.name
            if not dest.exists():
                dest.mkdir()
                for f,data in files.items():
                    with (dest/f).open("xb") as stream:
                        stream.write(data)
            for f,data in files.items():
                if (dest/f).read_bytes()!=data:
                    raise ValueError(f)
            print("Verified", dest.name)
    print(len(builds), "add-ins packaged at", archive)


if __name__ == "__main__":
    main()
