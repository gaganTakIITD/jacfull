#!/usr/bin/env python3
import re
from pathlib import Path

PORTED = Path(__file__).resolve().parents[1] / "legalforge-jac-ui" / "components" / "ported"
FRONT = Path(__file__).resolve().parents[1] / "frontend-ui" / "src" / "components"


def lucide_list(jsx: Path) -> str:
    t = jsx.read_text(encoding="utf-8")
    m = re.search(r"import\s+\{([^}]+)\}\s+from\s+['\"]lucide-react['\"]", t, re.DOTALL)
    if not m:
        return ""
    parts = [p.strip() for p in m.group(1).split(",") if p.strip()]
    return ", ".join(parts)


def fix_file(cl: Path) -> None:
    jsx = FRONT / cl.relative_to(PORTED).with_suffix(".jsx")
    t = cl.read_text(encoding="utf-8")
    t = t.replace("{ {", "{").replace("  };", " }")
    t = re.sub(
        r"cl import from (\.\S+?)\s+\{",
        lambda m: "cl import from " + m.group(1).replace("/", ".") + " {",
        t,
    )
    if jsx.exists():
        luc = lucide_list(jsx)
        if luc:
            t = re.sub(
                r'cl import from "lucide-react" \{[^}]+\}',
                f'cl import from "lucide-react" {{ {luc} }}',
                t,
                count=1,
            )
    t = t.replace("../../lib/constants", "../../lib/constants.js")
    t = t.replace("../../lib/api ", "../../lib/api.js ")
    cl.write_text(t, encoding="utf-8")


for f in PORTED.rglob("*.cl.jac"):
    fix_file(f)
print("done", len(list(PORTED.rglob("*.cl.jac"))))
