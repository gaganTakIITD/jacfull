cl import from "framer-motion" { motion }

def audit_card(e: dict, i: int) -> JsxElement {
    ts = "";
    if e["timestamp"] {
        ts = e["timestamp"][11:19];
    }
    return
        <motion.article
            key={(e["timestamp"] if e["timestamp"] else "") + "-" + str(i)}
            className="audit-card"
            initial={{"opacity": 0, "y": 8}}
            animate={{"opacity": 1, "y": 0}}
            transition={{"delay": i * 0.03}}
        >
            <motion.div className="audit-top">
                <strong>{(e["agent"] if e["agent"] else "")}</strong>
                <span className="mono">{ts}</span>
            </motion.div>
            <span className="audit-action">{(e["action"] if e["action"] else "")}</span>
            <p>{(e["details"] if e["details"] else "")}</p>
        </motion.article>;
}

def:pub AgentTimeline(auditLog: list) -> JsxElement {
    items = auditLog;
    if not items {
        items = [];
    }
    if len(items) == 0 {
        return <span />;
    }
    start = max(0, len(items) - 12);
    slice_items = [];
    for i in range(len(items) - 1, start - 1, -1) {
        slice_items.append(items[i]);
    }
    cards = [];
    for i in range(len(slice_items)) {
        cards.append(audit_card({"e": slice_items[i], "i": i}));
    }

    return
        <motion.section
            className="audit-section panel"
            initial={{"opacity": 0}}
            animate={{"opacity": 1}}
        >
            <h3>Immutable audit trail</h3>
            <p className="muted">Every walker action logged for legal provenance.</p>
            <motion.div className="audit-grid">{cards}</motion.div>
        </motion.section>;
}
