#!/usr/bin/env python3
"""Port frontend-ui components to legalforge-jac-ui/components/ported/*.cl.jac"""
from __future__ import annotations

import re
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
COMP = ROOT / "frontend-ui" / "src" / "components"
DST = ROOT / "legalforge-jac-ui" / "components" / "ported"

NPM = ("react", "react-dom", "framer-motion", "lucide-react", "@react-spring/web")


def fix_imports(text: str) -> str:
    out: list[str] = []
    i = 0
    lines = text.splitlines()
    while i < len(lines):
        line = lines[i]
        if line.startswith("import ") and " from " not in line:
            block = [line]
            i += 1
            while i < len(lines) and " from " not in lines[i]:
                block.append(lines[i])
                i += 1
            if i < len(lines):
                block.append(lines[i])
                i += 1
            joined = " ".join(x.strip().rstrip(",") for x in block)
            m = re.search(r"import\s+(.+?)\s+from\s+['\"]([^'\"]+)['\"]", joined)
            if m:
                spec, mod = m.group(1), m.group(2)
                out.append(_format_import(spec, mod))
            continue
        m = re.match(r"^import\s+(.+?)\s+from\s+['\"]([^'\"]+)['\"]\s*;?\s*$", line)
        if m:
            out.append(_format_import(m.group(1), m.group(2)))
        elif line.strip().startswith("import './") or line.strip().startswith('import "./'):
            pass
        else:
            out.append(line)
        i += 1
    return "\n".join(out)


def _format_import(spec: str, mod: str) -> str:
    spec = spec.strip()
    if spec.startswith("{") and " as " in spec:
        spec = spec.replace(" as ", " as ")  # keep aliases
    if mod.startswith("."):
        p = mod.replace(".jsx", "").replace(".js", "")
        if p.startswith("./"):
            p = p[2:]
        return f"cl import from .{p} {{ {spec} }};"
    if mod in NPM or mod.startswith("@") or "-" in mod.split("/")[0]:
        return f'cl import from "{mod}" {{ {spec} }};'
    return f"import {spec} from '{mod}';"


def fix_exports(text: str) -> str:
    text = re.sub(r"export\s+default\s+function\s+(\w+)", r"def:pub \1", text)
    text = re.sub(r"export\s+function\s+(\w+)", r"def:pub \1", text)
    text = re.sub(r"export\s+const\s+(\w+)\s*=", r"glob \1 =", text)
    return text


def port_file(src: Path, dst: Path) -> None:
    text = fix_exports(fix_imports(src.read_text(encoding="utf-8")))
    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_text(text, encoding="utf-8")


def main() -> None:
    if DST.exists():
        shutil.rmtree(DST)
    for jsx in COMP.rglob("*.jsx"):
        rel = jsx.relative_to(COMP)
        port_file(jsx, DST / rel.with_suffix(".cl.jac"))
    print(f"Ported {len(list(DST.rglob('*.cl.jac')))} components to {DST}")


if __name__ == "__main__":
    main()
