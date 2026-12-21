from pathlib import Path
import subprocess

Path("build").mkdir(exist_ok=True)
subprocess.run([r"C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe",
                "/nologo", "/platform:x86", r"/out:build\test.exe", r"tests\Run.cs"], check=True)
subprocess.run([r"build\test.exe"], check=True)
