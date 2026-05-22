cl import from "framer-motion" { motion }
cl import from "lucide-react" { Zap, Scale, GitBranch }
cl import from ...lib.constants { getWalkerByFinding }

def issue_chip(issue: dict, i: int, activeId: str, onSelect: any) -> JsxElement {
    iconBlock = <Zap size={14} />;
    if issue["type"] == "compliance" {
        iconBlock = <Scale size={14} />;
    }
    issue_type = issue["type"];
    if not issue_type {
        issue_type = "";
    }
    walker_name = getWalkerByFinding()[issue_type];
    if not walker_name {
        walker_name = issue_type + "_walker";
    }
    severity = issue["severity"];
    if not severity {
        severity = "medium";
    }
    sev = str(severity).lower();
    severity_label = issue["severity"];
    if not severity_label {
        severity_label = "flagged";
    }
    cls = "issue-chip panel kind-" + str(issue["type"]);
    if activeId == issue["id"] {
        cls = "issue-chip panel active kind-" + str(issue["type"]);
    }
    return
        <motion.button
            key={issue["id"]}
            type="button"
            className={cls}
            onClick={lambda { onSelect(issue); }}
            initial={{"opacity": 0, "x": 16}}
            animate={{"opacity": 1, "x": 0}}
            transition={{"delay": i * 0.04}}
            whileHover={{"y": -2}}
        >
            <div className="issue-chip-row">
                <span className={"issue-kind " + issue["type"]}>
                    {iconBlock} {issue["type"]}
                </span>
                <span className={"sev sev-" + sev}>{severity_label}</span>
            </div>
            <strong>{issue["title"]}</strong>
            <p>{issue["body"]}</p>
            <span className="walker-trace mono">
                <GitBranch size={11} /> found by {walker_name}
            </span>
        </motion.button>;
}

def:pub IssueSpotlight(issues: list, activeId: str = "", onSelect: any = None) -> JsxElement {
    if not issues or len(issues) == 0 {
        return
            <motion.div className="issues-empty panel">
                <p>No critical issues in the top layer — open the Report tab for the full executive summary.</p>
            </motion.div>;
    }
    chips = [];
    for i in range(len(issues)) {
        chips.append(issue_chip({"issue": issues[i], "i": i, "activeId": activeId, "onSelect": onSelect}));
    }
    return
        <motion.section className="issues-section">
            <div className="issues-head">
                <h3>Issues spotlight</h3>
                <span className="muted">Click to inspect on the graph</span>
            </div>
            <div className="issues-scroller">{chips}</div>
        </motion.section>;
}
