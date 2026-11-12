#!/usr/bin/env python3
"""Reject parser recovery in the current Modular standard library and examples."""

from __future__ import annotations

import os
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parent.parent
modular = Path(sys.argv[1] if len(sys.argv) > 1 else ROOT.parent / "modular").resolve()
mojo = next(
    (p for p in (modular / "Mojo", modular / "mojo") if (p / "stdlib/std").is_dir()),
    None,
)
if mojo is None:
    sys.exit(f"Mojo sources not found under {modular}")

directories = [
    mojo / "stdlib/std",
    mojo / "stdlib/benchmarks",
    mojo / "stdlib/test",
    mojo / "examples",
]
docs = next((p for p in (mojo / "docs/code", mojo / "docs/site/code") if p.is_dir()), None)
if docs is None or not all(p.is_dir() for p in directories):
    sys.exit(f"Expected Modular source sets not found under {mojo}")
directories.append(docs)
# Compile-fail examples are included: semantic diagnostics are valid syntax.
files = sorted({
    p
    for directory in directories
    for p in directory.rglob("*")
    if p.suffix in (".mojo", ".🔥")
})
if not files:
    sys.exit("No Mojo sources found")

grammar = Path(os.environ.get("GRAMMAR_DIR", ROOT / "grammars/mojo")).resolve()
cli = os.environ.get("TREE_SITTER", "tree-sitter")
env = dict(os.environ)
env.setdefault("XDG_CACHE_HOME", "/tmp/zed-mojo-tree-sitter-cache")
with tempfile.NamedTemporaryFile(mode="w", suffix=".paths") as paths:
    paths.write("\n".join(map(str, files)) + "\n")
    paths.flush()
    result = subprocess.run(
        [cli, "parse", "--grammar-path", str(grammar), "--quiet", "--paths", paths.name],
        cwd=grammar,
        env=env,
        check=False,
    )
print(f"Parsed {len(files)} Modular files across {len(directories)} source sets", flush=True)
sys.exit(result.returncode)
