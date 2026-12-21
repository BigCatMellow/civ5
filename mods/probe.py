"""Run extra simulated events using a trusted Strategic Motion v1 source checkout."""
import argparse
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("source", type=Path, help="Trusted local Strategic Motion source directory")
source = parser.parse_args().source.resolve()
here = Path(__file__).resolve().parent
with tempfile.TemporaryDirectory() as tmp:
    folder = Path(tmp)
    for name in ("src/Motion.lua", "tests/Run.cs", "tests/test.lua", "tests/run.py"):
        target = folder / name
        target.parent.mkdir(exist_ok=True)
        shutil.copyfile(source / name, target)
    with (folder / "tests/test.lua").open("ab") as harness:
        harness.write(b"\n" + (here / "events.lua").read_bytes())
    subprocess.run([sys.executable, "tests/run.py"], cwd=folder, check=True)
