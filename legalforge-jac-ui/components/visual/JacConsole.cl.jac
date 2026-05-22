cl import from "framer-motion" { motion, AnimatePresence }
cl import from "lucide-react" { Terminal }
cl import from ...lib.constants { getAgents, agent_by_key }

glob CONSOLE_TEMPLATES = {
    "parser": [
        "walker parser_walker spawned at root",
        "visiting node §1 — definitions",
        "visiting node §3 — term",
        "visiting node §5.2 — liability cap",
        "visiting node §6.1 — indemnity",
        "visiting node §11 — data",
        "visiting node §14 — termination",
        "parser exit · 6 clause nodes attached",
    ],
    "contradiction": [
        "walker contradiction_walker spawned",
        "pair (§5.2 ↔ §6.1) → embedding similarity 0.81",
        "pair (§5.2 ↔ §6.1) → semantic conflict detected",
        "CONFLICT severity=direct registered on edge",
        "pair (§3 ↔ §14) → no conflict",
        "contradiction exit · 1 conflict edge",
    ],
    "compliance": [
        "walker compliance_walker spawned",
        "cross-ref UCC §2-719 against §5.2",
        "cross-ref GDPR Art. 28 against §11",
        "flag: §11 lacks subprocessor disclosure",
        "compliance exit · 1 statute issue",
    ],
    "risk": [
        "walker risk_walker spawned",
        "rubric.weight = {liability:0.4, term:0.2, data:0.4}",
        "§5.2 risk = 0.84 (critical)",
        "§6.1 risk = 0.78 (high)",
        "§11 risk = 0.62 (high)",
        "avg risk = 0.71",
    ],
    "negotiation": [
        "walker negotiation_walker spawned",
        "proposer drafting redline for §5.2",
        "critic scoring redline · pass",
        "proposer drafting redline for §6.1",
        "critic scoring redline · pass",
        "negotiation exit · 2 proposals",
    ],
    "report": [
        "walker report_walker spawned",
        "aggregating findings across nodes",
        "building executive summary",
        "audit log persisted · 18 entries",
        "report exit · ready",
    ],
};

def agent_color(key: str) -> str {
    a = agent_by_key(key);
    return (a["color"] if a["color"] else "#94a3b8");
}

def console_line_row(l: dict) -> JsxElement {
    return
        <motion.div
            key={l["id"]}
            className="console-line"
            initial={{"opacity": 0, "y": 6}}
            animate={{"opacity": 1, "y": 0}}
            exit={{"opacity": 0}}
            transition={{"duration": 0.25}}
        >
            <span className="console-ts mono">{(l["ts"] if l["ts"] else "--:--:--.---")}</span>
            <span className="console-agent mono" style={{"color": l["color"]}}>
                {l["agent"]}
            </span>
            <span className="console-arrow" style={{"color": l["color"]}}>
                ›
            </span>
            <span className="console-text">{l["text"]}</span>
        </motion.div>;
}

def:pub JacConsole(agentStatus: dict) -> JsxElement {
    has lines: list = [];
    has lastStatus: dict = {};
    has lastEmit: dict = {};

    can with agentStatus entry {
        agents = getAgents();
        next_lines = [];
        for a in agents {
            key = a["key"];
            prev = (lastStatus[key] if lastStatus[key] else "");
            cur = (agentStatus[key] if agentStatus[key] else "");
            if cur and cur != prev {
                tpl = (CONSOLE_TEMPLATES[key] if CONSOLE_TEMPLATES[key] else []);
                slice_len = len(tpl);
                if cur != "done" {
                    slice_len = max(1, len(tpl) - 2);
                }
                from_idx = (lastEmit[key] if lastEmit[key] else 0);
                idx = from_idx;
                while idx < slice_len {
                    text = tpl[idx];
                    next_lines.append(
                        {
                            "id": key + "-" + str(idx) + "-" + str(Date.now()),
                            "agent": key,
                            "color": agent_color(key),
                            "text": text,
                            "ts": "--:--:--.---",
                        }
                    );
                    idx = idx + 1;
                }
                lastEmit[key] = slice_len;
                lastStatus[key] = cur;
            }
        }
        if len(next_lines) > 0 {
            merged = lines + next_lines;
            if len(merged) > 60 {
                merged = merged[len(merged) - 60 :];
            }
            lines = merged;
        }
    }

    idleBlock = <span />;
    if len(lines) == 0 {
        idleBlock =
            <motion.div
                key="idle"
                className="console-line idle"
                initial={{"opacity": 0}}
                animate={{"opacity": 1}}
                exit={{"opacity": 0}}
            >
                <span className="console-ts mono">--:--:--.---</span>
                <span className="console-arrow">›</span>
                <span className="console-text">awaiting walker spawn…</span>
            </motion.div>;
    }

    rows = [];
    for i in range(len(lines)) {
        rows.append(console_line_row({"l": lines[i]}));
    }

    return
        <section className="jac-console panel">
            <header className="console-head">
                <div>
                    <Terminal size={14} />
                    <span>jac runtime · walker traces</span>
                </div>
                <span className="console-pid mono">pid 0x7f3a · graph_root</span>
            </header>
            <div className="console-body">
                <AnimatePresence initial={False}>
                    {idleBlock}
                    {rows}
                </AnimatePresence>
            </div>
        </section>;
}
