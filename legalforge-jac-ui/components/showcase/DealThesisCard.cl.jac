cl import from "framer-motion" { motion }
cl import from "lucide-react" { Sparkles, Target, CheckCircle2 }

def format_doc_type(doc_type: str) -> str {
    if not doc_type {
        return "";
    }
    return doc_type.replace("_", " ").title();
}

def priority_row(item: str, i: int) -> JsxElement {
    return
        <motion.li
            key={str(i)}
            initial={{"opacity": 0, "x": -6}}
            animate={{"opacity": 1, "x": 0}}
            transition={{"delay": 0.12 + i * 0.04}}
        >
            <CheckCircle2 size={14} />
            {item}
        </motion.li>;
}

def:pub DealThesisCard(intent: dict = {}, documentType: str = "", demoMode: bool = False) -> JsxElement {
    if not intent {
        return <span />;
    }
    deal_thesis = intent["deal_thesis"];
    why_enter = intent["why_parties_enter"];
    if not deal_thesis and not why_enter {
        return <span />;
    }
    priorities = intent["review_priorities"];
    if not priorities {
        priorities = [];
    }
    doc_type = documentType;
    if not doc_type {
        doc_type = intent["document_type"];
    }
    if not doc_type {
        doc_type = "";
    }
    docLabel = format_doc_type(doc_type);
    thesis = intent["deal_thesis"];
    if not thesis {
        thesis = intent["why_parties_enter"];
    }
    subBlock = <span />;
    if why_enter and deal_thesis and why_enter != deal_thesis {
        subBlock = <p className="deal-thesis-card__sub">{why_enter}</p>;
    }
    prioRows = [];
    for i in range(len(priorities)) {
        prioRows.append(priority_row({"item": priorities[i], "i": i}));
    }
    prioBlock = <span />;
    if len(prioRows) > 0 {
        prioBlock = prioRows;
    }
    docBlock = <span />;
    if docLabel {
        docBlock = docLabel;
    }
    demoBadge = <span />;
    if demoMode {
        demoBadge = <span className="deal-thesis-card__badge">Demo analysis</span>;
    }

    return
        <motion.div
            className="deal-thesis-card glass-card"
            initial={{"opacity": 0, "y": 10}}
            animate={{"opacity": 1, "y": 0}}
            transition={{"duration": 0.35}}
        >
            <motion.div
                className="deal-thesis-card__header"
                initial={{"opacity": 0, "y": 6}}
                animate={{"opacity": 1, "y": 0}}
                transition={{"delay": 0.05, "duration": 0.3}}
            >
                <motion.div className="deal-thesis-card__icon" aria-hidden={True}>
                    <Sparkles size={18} />
                </motion.div>
                <div>
                    <span className="eyebrow">Deal thesis</span>
                    <h3 className="deal-thesis-card__title">Why this agreement exists</h3>
                </div>
                {demoBadge}
            </motion.div>
            <motion.p
                className="deal-thesis-card__thesis"
                initial={{"opacity": 0}}
                animate={{"opacity": 1}}
                transition={{"delay": 0.1, "duration": 0.35}}
            >
                {thesis}
            </motion.p>
            {subBlock}
            {prioBlock}
            {docBlock}
        </motion.div>;
}
