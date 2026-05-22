cl import from "framer-motion" { motion }
cl import from "lucide-react" { ScrollText }

def:pub makeCaseId() -> str {
    yr = new(Date).getFullYear();
    seed = int(Math.floor(Math.random() * 9000.0 + 1000.0));
    seed_str = str(seed);
    while len(seed_str) < 4 {
        seed_str = "0" + seed_str;
    }
    return "LF-" + str(yr) + "-" + seed_str;
}

def:pub CaseFile(
    caseId: str = "",
    title: str = "Pending intake",
    jurisdiction: str = "—",
    perspective: str = "—",
    status: str = "Drafting",
    walkerCount: any = None,
    clauseCount: any = None,
    compact: bool = False,
) -> JsxElement {
    compactClass = "case-file compact" if compact else "case-file";
    idLabel = caseId if caseId else "LF-────-────";
    walkerBlock = <span />;
    clauseBlock = <span />;
    if walkerCount is not None {
        walkerBlock =
            <motion.div>
                <span>Walkers</span>
                <strong>{walkerCount}/6</strong>
            </motion.div>;
    }
    if clauseCount is not None {
        clauseBlock =
            <motion.div>
                <span>Clauses</span>
                <strong>{clauseCount}</strong>
            </motion.div>;
    }

    return
        <motion.div
            className={compactClass}
            initial={{"opacity": 0, "y": 10}}
            animate={{"opacity": 1, "y": 0}}
            transition={{"duration": 0.5}}
        >
            <motion.div className="case-file-header">
                <motion.div className="case-file-seal">
                    <ScrollText size={14} />
                </motion.div>
                <motion.div>
                    <span className="case-file-eyebrow">Matter file</span>
                    <span className="case-file-id mono">{idLabel}</span>
                </motion.div>
                <span className="case-file-status mono">{status}</span>
            </motion.div>
            <motion.div className="case-file-meta">
                <motion.div>
                    <span>Title</span>
                    <strong>{title}</strong>
                </motion.div>
                <motion.div>
                    <span>Jurisdiction</span>
                    <strong>{jurisdiction}</strong>
                </motion.div>
                <motion.div>
                    <span>Lens</span>
                    <strong>{perspective}</strong>
                </motion.div>
                {walkerBlock}
                {clauseBlock}
            </motion.div>
        </motion.div>;
}
