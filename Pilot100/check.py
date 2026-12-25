"""Recheck the paragraph index and run Lean without leaving build artifacts."""
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
LEAN = shutil.which(os.environ.get("LEAN", "lean"))


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def check_index():
    src = (HERE / "Rules.lean").read_text(encoding="utf-8")
    readme = (HERE / "README.md").read_text(encoding="utf-8")
    lines = src.splitlines()
    markers = [i for i, line in enumerate(lines) if line.startswith("-- ASC ")]
    require(len(markers) == 100, "Expected 100 paragraph headers")
    ids, names, tests = set(), set(), 0
    for i, first in enumerate(markers):
        asc = lines[first].split()[2]
        require(re.fullmatch(r"\d{3}-\d{2}-\d{2}-\d+[A-Z]?", asc), asc)
        last = markers[i + 1] if i + 1 < len(markers) else lines.index("end Pilot100")
        part = lines[first:last]
        defs = [line.split()[1] for line in part if line.startswith("def ")]
        require(len(defs) == 1, f"{asc} must have exactly one definition")
        name = defs[0]
        require(asc not in ids and name not in names, f"Duplicate {asc} or {name}")
        ids.add(asc)
        names.add(name)
        cases = [line for line in part if line.startswith("example ")]
        require(len(set(cases)) >= 2, f"Missing examples for {asc}")
        require(all(line.startswith(f"example : {name} ") and
                    line.endswith(" := by decide") for line in cases), asc)
        tests += len(cases)
        link = f"[{asc}](Rules.lean#L{first+1}-L{first+len(part)-1})"
        entries = [line for line in readme.splitlines() if link in line]
        require(len(entries) == 1 and f"`{name}`" in entries[0] and
                f"| {len(cases)} |" in entries[0] and "#page=" in entries[0] and "https://" in entries[0],
                f"Broken index entry for {asc}")
    require(tests >= 261 and f"{tests} 个逐段测试" in readme
            and readme.count("](Rules.lean#L") == 100, "Count mismatch")
    print(f"{len(ids)} ASC IDs / {len(names)} definitions / {tests} examples", flush=True)


def check_lean():
    require(LEAN, "Lean 4.19.0 is required. Set LEAN to the executable path.")
    version = subprocess.check_output([LEAN, "--version"], cwd=ROOT, text=True)
    print(version.strip(), flush=True)
    with tempfile.TemporaryDirectory(prefix="asc100-") as tmp:
        dest = Path(tmp)
        (dest / "Pilot100").mkdir()
        if (ROOT / "lean-toolchain").is_file():
            shutil.copyfile(ROOT / "lean-toolchain", dest / "lean-toolchain")
        env = dict(os.environ, LEAN_PATH=tmp)
        extensions = sorted((ROOT / "Formalization/Rules").rglob("*.lean"))
        modules = []
        for path in extensions:
            stem = path.relative_to(ROOT).with_suffix("").as_posix()
            require(re.fullmatch(r"Formalization/Rules/[A-Z][A-Za-z0-9_]*", stem),
                    "Use Formalization/Rules/Name.lean for each extension")
            modules.append(stem)
        stems = ["USGAAP", "Workbench", "Pilot100/Rules", "Pilot100/Examples",
                 "Formalization/Adapters", "versions/examples/ContractLiability"] + modules
        for stem in stems:
            file = stem + ".lean"
            content = (ROOT / file).read_text(encoding="utf-8")
            require(not re.search(r"\b(sorry|admit|axiom|unsafe)\b", content), file)
            (dest / file).parent.mkdir(parents=True, exist_ok=True)
            (dest / file).write_text(content, encoding="utf-8")
            result = subprocess.run([LEAN, "-o", stem + ".olean", file],
                                    cwd=tmp, env=env, text=True,
                                    stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
            if result.returncode or "sorryAx" in result.stdout or "warning:" in result.stdout:
                raise SystemExit(result.stdout or f"Lean failed on {file}")
            print(f"PASS {file}", flush=True)
            if stem.endswith("Examples"):
                print(result.stdout, end="")
        if modules:
            imports = "".join("import " + stem.replace("/", ".") + "\n" for stem in stems)
            subprocess.run([LEAN, "-DwarningAsError=true", "--stdin"], input=imports,
                           text=True, cwd=tmp, env=env, check=True)


if __name__ == "__main__":
    check_index()
    check_lean()
