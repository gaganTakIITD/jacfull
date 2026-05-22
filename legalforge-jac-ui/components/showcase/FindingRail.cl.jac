cl import from "framer-motion" { motion, AnimatePresence }
cl import from "lucide-react" { CheckCircle2, X as XIcon }
cl import from ...lib.constants { getAgents }
cl import from ...lib.markdown { reportToHtml }
cl import from ..visual.AgentIcon { AgentIcon }
cl import from .ClauseDiff { ClauseDiff }
cl import from .DealThesisCard { DealThesisCard }

def sev_badge(s: str) -> JsxElement {
    label = s;
    if not label {
        label = "Medium";
    }
    c = label.lower();
    return <span className={"sev sev-" + c}>{label}</span>;
}

def find_clause(clauses: list, selectedClause: any) -> dict {
    for c in clauses {
        if c["id"] == selectedClause {
            return c;
        }
    }
    return {};
}

def rail_tab(id: str, label: str, mode: str, onMode: any) -> JsxElement {
    cls = "active" if mode == id else "";
    return
        <button
            key={id}
            type="button"
            role="tab"
            aria-selected={mode == id}
            className={cls}
            onClick={lambda { onMode(id); }}
        >
            {label}
        </button>;
}

def contrib_cell(a: dict, cls_len: int, results: dict, story: dict) -> JsxElement {
    count = "—";
    if a["key"] == "parser" {
        count = str(cls_len);
    } elif a["key"] == "contradiction" {
        citems = results["contradictions"];
        if not citems {
            citems = [];
        }
        count = str(len(citems));
    } elif a["key"] == "compliance" {
        citems = results["compliance_issues"];
        if not citems {
            citems = [];
        }
        count = str(len(citems));
    } elif a["key"] == "negotiation" {
        citems = results["proposals"];
        if not citems {
            citems = [];
        }
        count = str(len(citems));
    } elif a["key"] == "risk" {
        stats = story["stats"];
        if not stats {
            stats = {};
        }
        count = str((stats["riskPct"] if stats["riskPct"] else 0)) + "%";
    } elif a["key"] == "report" {
        count = "Ready";
    }
    return
        <div
            key={a["key"]}
            className="contrib-cell"
            style={{"borderColor": a["color"] + "40"}}
        >
            <AgentIcon agentKey={a["key"]} size={15} />
            <strong>{a["name"]}</strong>
            <span className="contrib-val">{count}</span>
        </div>;
}

def proposal_card(p: dict, i: int) -> JsxElement {
    clauseLbl = p["clause"];
    if not clauseLbl {
        clauseLbl = "";
    }
    impactLbl = p["impact"];
    if not impactLbl {
        impactLbl = "";
    }
    orig = p["original"];
    if not orig {
        orig = "";
    }
    proposed = p["proposed"];
    if not proposed {
        proposed = "";
    }
    rationaleBlock = <span />;
    rat = p["rationale"];
    if rat {
        rationaleBlock = <p className="redline-rationale">{rat}</p>;
    }
    return
        <motion.div
            key={str(i)}
            className="redline-card"
            initial={{"opacity": 0, "y": 8}}
            animate={{"opacity": 1, "y": 0}}
            transition={{"delay": i * 0.05}}
        >
            <div className="redline-head">
                <div>
                    <span className="mono">{clauseLbl}</span>
                    {sev_badge({"s": impactLbl})}
                </div>
                <div className="redline-actions">
                    <button type="button" className="redline-btn good">
                        <CheckCircle2 size={13} /> Accept
                    </button>
                    <button type="button" className="redline-btn bad">
                        <XIcon size={13} /> Reject
                    </button>
                </div>
            </div>
            <ClauseDiff original={orig} proposed={proposed} />
            {rationaleBlock}
        </motion.div>;
}

def:pub FindingRail(
    mode: str = "overview",
    onMode: any = None,
    results: dict = {},
    selectedClause: str = "",
    selectedIssue: dict = {},
    story: dict = {},
) -> JsxElement {
    cls = results["clauses"];
    if not cls {
        cls = [];
    }
    clause = find_clause(cls, selectedClause);
    issueFocus = <span />;
    if selectedIssue {
        issTitle = selectedIssue["title"];
        if not issTitle {
            issTitle = "";
        }
        issBody = selectedIssue["body"];
        if not issBody {
            issBody = "";
        }
        issueFocus =
            <motion.div className="rail-focus">
                <span className="eyebrow">Selected issue</span>
                <strong>{issTitle}</strong>
                <p>{issBody}</p>
            </motion.div>;
    }

    overviewPane = <span />;
    if mode == "overview" {
        agents = getAgents();
        contrib = [];
        for i in range(len(agents)) {
            contrib.append(contrib_cell({"a": agents[i], "cls_len": len(cls), "results": results, "story": story}));
        }
        subhead = story["subhead"];
        if not subhead {
            subhead = "";
        }
        overviewPane =
            <>
                <h4>Swarm summary</h4>
                <p className="muted">{subhead}</p>
                <div className="contrib-grid">{contrib}</div>
                {issueFocus}
            </>;
    }

    clausePane = <p className="muted">Click a graph node or issue card to inspect clause text.</p>;
    clauseId = clause["id"];
    if mode == "clause" and selectedClause and clauseId {
        risk_score = clause["risk_score"];
        if not risk_score {
            risk_score = 0;
        }
        riskW = int(risk_score * 100);
        cid = clause["clause_id"];
        if not cid {
            cid = "";
        }
        rlevel = clause["risk_level"];
        if not rlevel {
            rlevel = "";
        }
        ctitle = clause["title"];
        if not ctitle {
            ctitle = "";
        }
        ctext = clause["text"];
        if not ctext {
            ctext = "";
        }
        clausePane =
            <>
                <div className="clause-meta">
                    <span className="mono">{cid}</span>
                    {sev_badge({"s": rlevel})}
                </div>
                <h4>{ctitle}</h4>
                <p className="clause-text">{ctext}</p>
                <div className="risk-bar">
                    <span style={{"width": str(riskW) + "%"}} />
                </div>
            </>;
    }

    negotiatePane = <span />;
    if mode == "negotiate" {
        proposals = results["proposals"];
        if not proposals {
            proposals = [];
        }
        emptyMsg = <span />;
        if len(proposals) == 0 {
            emptyMsg = <p className="muted" style={{"marginTop": 16}}>No negotiation proposals for this contract.</p>;
        }
        cards = [];
        for i in range(len(proposals)) {
            cards.append(proposal_card({"p": proposals[i], "i": i}));
        }
        negotiatePane =
            <div className="proposals-list">
                <h4>Redline proposals</h4>
                <p className="muted">
                    Side-by-side diff. Strikethrough is removed, gold is added by the Negotiation walker.
                </p>
                {emptyMsg}
                {cards}
            </div>;
    }

    reportPane = <span />;
    if mode == "report" {
        reportText = results["report"];
        if not reportText {
            reportText = "No report generated.";
        }
        contract_intent = results["contract_intent"];
        if not contract_intent {
            contract_intent = {};
        }
        document_type = results["document_type"];
        if not document_type {
            document_type = "";
        }
        demo_mode = results["demo_mode"];
        if not demo_mode {
            demo_mode = False;
        }
        htmlBody = reportToHtml(reportText);
        reportPane =
            <div className="report-pane">
                <DealThesisCard
                    intent={contract_intent}
                    documentType={document_type}
                    demoMode={demo_mode}
                />
                <motion.div
                    className="report-html glass-card"
                    initial={{"opacity": 0, "y": 8}}
                    animate={{"opacity": 1, "y": 0}}
                    transition={{"delay": 0.08, "duration": 0.35}}
                    dangerouslySetInnerHTML={{"__html": htmlBody}}
                />
            </div>;
    }

    paneKey = mode + "-" + selectedClause;
    if selectedIssue {
        issId = selectedIssue["id"];
        if not issId {
            issId = "";
        }
        paneKey = paneKey + "-" + issId;
    }
    paneBody = overviewPane;
    if mode == "clause" {
        paneBody = clausePane;
    } elif mode == "negotiate" {
        paneBody = negotiatePane;
    } elif mode == "report" {
        paneBody = reportPane;
    }

    return
        <motion.aside className="finding-rail panel" layout={True}>
            <div className="rail-tabs" role="tablist">
                {rail_tab({"id": "overview", "label": "Overview", "mode": mode, "onMode": onMode})}
                {rail_tab({"id": "clause", "label": "Clause", "mode": mode, "onMode": onMode})}
                {rail_tab({"id": "negotiate", "label": "Negotiate", "mode": mode, "onMode": onMode})}
                {rail_tab({"id": "report", "label": "Report", "mode": mode, "onMode": onMode})}
            </div>
            <AnimatePresence mode="wait">
                <motion.div
                    key={paneKey}
                    className="rail-pane"
                    initial={{"opacity": 0, "y": 6}}
                    animate={{"opacity": 1, "y": 0}}
                    exit={{"opacity": 0}}
                >
                    {paneBody}
                </motion.div>
            </AnimatePresence>
        </motion.aside>;
}
