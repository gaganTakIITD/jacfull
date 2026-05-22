cl import from "framer-motion" { motion }
cl import from ...lib.jac_snippets { getJacSnippets, tokenizeJac }

glob TABS = [
    {"key": "contradiction", "label": "walker_contradiction.jac"},
    {"key": "parser", "label": "walker_parser.jac"},
    {"key": "risk", "label": "walker_risk.jac"},
];

def tab_btn(key: str, label: str, active: str, set_active: any) -> JsxElement {
    cls = "jac-tab mono";
    if active == key {
        cls = cls + " active";
    }
    return
        <button key={key} type="button" className={cls} onClick={lambda { set_active(key); }}>
            {label}
        </button>;
}

def:pub JacCodeBlock() -> JsxElement {
    has active: str = "contradiction";
    tokens = tokenizeJac((getJacSnippets()[active] if getJacSnippets()[active] else ""));
    spans = [];
    for i in range(len(tokens)) {
        t = tokens[i];
        spans.append(
            <span key={i} className={"tok-" + t["k"]}>
                {t["v"]}
            </span>
        );
    }
    tabs = [];
    for i in range(len(TABS)) {
        tabs.append(
            tab_btn({
                "key": TABS[i]["key"],
                "label": TABS[i]["label"],
                "active": active,
                "set_active": lambda k: str { active = k; },
            })
        );
    }
    return
        <motion.div
            className="jac-code panel"
            initial={{"opacity": 0, "y": 16}}
            whileInView={{"opacity": 1, "y": 0}}
            viewport={{"once": True}}
        >
            <div className="jac-code-bar">
                <div className="jac-dots">
                    <span />
                    <span />
                    <span />
                </div>
                <div className="jac-tabs">{tabs}</div>
                <span className="jac-runtime mono">jac · runtime</span>
            </div>
            <pre className="jac-pre">
                <code>{spans}</code>
            </pre>
        </motion.div>;
}
