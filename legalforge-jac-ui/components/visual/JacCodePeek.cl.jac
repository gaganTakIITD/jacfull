cl import from "framer-motion" { motion, AnimatePresence }
cl import from "lucide-react" { Code2, ChevronDown }
cl import from ...lib.constants { agent_by_key }
cl import from ...lib.jac_code { getJacCode }

def tab_button(key: str, label: str, active: str, set_active: any) -> JsxElement {
    a = agent_by_key(key);
    tabClass = "jac-peek-tab active" if active == key else "jac-peek-tab";
    tabStyle = {};
    if active == key {
        tabStyle = {"color": a["color"], "borderColor": a["color"] + "55"};
    }
    return
        <button
            key={key}
            type="button"
            className={tabClass}
            onClick={lambda { set_active(key); }}
            style={tabStyle}
        >
            {label}
        </button>;
}

def:pub JacCodePeek(defaultAgent: str = "contradiction") -> JsxElement {
    has active: str = defaultAgent;
    has open: bool = False;

    agent = agent_by_key(active);
    code = (getJacCode()[active] if getJacCode()[active] else "");
    toggleClass = "jac-peek-toggle open" if open else "jac-peek-toggle";
    bodyBlock = <span />;

    if open {
        bodyBlock =
            <motion.div
                className="jac-peek-body"
                initial={{"height": 0, "opacity": 0}}
                animate={{"height": "auto", "opacity": 1}}
                exit={{"height": 0, "opacity": 0}}
                transition={{"duration": 0.3}}
            >
                <div className="jac-peek-tabs">
                    {tab_button({"key": "parser", "label": "Parser", "active": active, "set_active": lambda k: str { active = k; }})}
                    {tab_button({"key": "contradiction", "label": "Contradictions", "active": active, "set_active": lambda k: str { active = k; }})}
                    {tab_button({"key": "compliance", "label": "Compliance", "active": active, "set_active": lambda k: str { active = k; }})}
                    {tab_button({"key": "risk", "label": "Risk Scorer", "active": active, "set_active": lambda k: str { active = k; }})}
                    {tab_button({"key": "negotiation", "label": "Negotiation", "active": active, "set_active": lambda k: str { active = k; }})}
                    {tab_button({"key": "report", "label": "Report", "active": active, "set_active": lambda k: str { active = k; }})}
                </div>
                <pre className="jac-peek-code">
                    <code>{code}</code>
                </pre>
            </motion.div>;
    }

    return
        <div className="jac-peek">
            <button
                type="button"
                className={toggleClass}
                onClick={lambda { open = not open; }}
            >
                <Code2 size={14} />
                <span>View Jac walker source</span>
                <code className="mono">{(agent["file"] if agent["file"] else "")}</code>
                <ChevronDown size={14} className="chev" />
            </button>
            <AnimatePresence initial={False}>{bodyBlock}</AnimatePresence>
        </div>;
}
