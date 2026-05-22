cl import from "framer-motion" { motion }

glob SAMPLE_LINES: list = [
    "walker contradiction_walker {",
    "  has clauses: list = [];",
    "",
    "  can collect with clause entry {",
    "    here.clauses.append(visitor);",
    "  }",
    "",
    "  can analyze with clause exit {",
    "    for pair in pairwise(here.clauses) {",
    "      if conflicts(pair) {",
    "        spawn contradiction_edge(pair);",
    "      }",
    "    }",
    "  }",
    "}",
];

def pad_line_num(n: int) -> str {
    s = str(n);
    if len(s) < 2 {
        return " " + s;
    }
    return s;
}

def:pub CodeBadge() -> JsxElement {
    lines: list = [];
    for i in range(len(SAMPLE_LINES)) {
        line = SAMPLE_LINES[i];
        lines.append(
            <span key={i} className="code-line">
                <span className="code-gutter">{pad_line_num(i + 1)}</span>
                <span className="code-text">{line}</span>
            </span>
        );
    }

    return
        <motion.div
            className="code-badge"
            initial={{"opacity": 0, "y": 10}}
            whileInView={{"opacity": 1, "y": 0}}
            viewport={{"once": True}}
            transition={{"duration": 0.5}}
        >
            <motion.div className="code-badge-head">
                <motion.div className="code-dots">
                    <span />
                    <span />
                    <span />
                </motion.div>
                <span className="mono">walker_contradiction.jac</span>
                <span className="code-tag mono">jac</span>
            </motion.div>
            <pre className="code-body">
                <code>{lines}</code>
            </pre>
        </motion.div>;
}
