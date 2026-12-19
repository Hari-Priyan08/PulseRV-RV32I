"""Check program images and archived summaries without modifying the checkout."""
from pathlib import Path
import re
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parent
core = root / "core"
with tempfile.TemporaryDirectory() as directory:
    for name in ("arith", "p1", "p2", "p3", "p4", "trace"):
        source = Path(directory) / (name + ".s")
        source.write_bytes((core / source.name).read_bytes())
        subprocess.run([sys.executable, str(core / "assemble.py"), str(source)], check=True)
        image = source.with_suffix(".hex")
        if image.read_text().split() != (core / image.name).read_text().split():
            sys.exit(f"Image mismatch: {name}")

counts = {"tb_primitives": 178, "tb_control": 111, "tb_arith_core": 33}
counts.update({f"run_{name}": 100 for name in ("p1", "p2", "p3", "p4", "trace")})
for top, passed in counts.items():
    folder = root / "primitives" if top == "tb_primitives" else core
    log = (folder / "evidence" / (top + ".log")).read_text()
    if re.findall(r"^SUMMARY .*", log, re.MULTILINE) != [f"SUMMARY passed={passed} failed=0"]:
        sys.exit(f"Unexpected summary: {top}")
print(f"6 images matched. Archived summaries report {sum(counts.values())} passing checks.")
