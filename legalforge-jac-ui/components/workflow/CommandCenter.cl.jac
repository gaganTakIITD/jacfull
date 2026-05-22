cl import from "framer-motion" { motion }
cl import from "lucide-react" { RefreshCw, Download }
cl import from ..ForceGraph { ForceGraph }
cl import from ..visual.VerdictCard { VerdictCard }
cl import from ..showcase.StoryBanner { StoryBanner }
cl import from ..showcase.IssueSpotlight { IssueSpotlight }
cl import from ..showcase.FindingRail { FindingRail }
cl import from ..showcase.AgentTimeline { AgentTimeline }
cl import from ..visual.JacCodePeek { JacCodePeek }
cl import from ...lib.analysis { buildStory }

def:pub CommandCenter(
    results: dict,
    onRestart: any,
    caseId: str = "",
    timeSavedMin: any = None,
) -> JsxElement {
    has railMode: str = "overview";
    has selectedClause: any = None;
    has activeIssue: any = None;
    has graphFocus: any = None;
    has seeded: bool = False;

    if not seeded and results {
        contras = results["contradictions"];
        if not contras {
            contras = [];
        }
        if len(contras) > 0 {
            fc = contras[0];
            if fc["clause_a_id"] {
                activeIssue = {
                    "type": "contradiction",
                    "id": str(fc["clause_a"]) + "-" + str(fc["clause_b"]),
                    "title": "§" + str(fc["clause_a"]) + " ↔ §" + str(fc["clause_b"]),
                    "body": fc["description"],
                    "severity": fc["severity"],
                    "clauseAId": fc["clause_a_id"],
                    "clauseBId": fc["clause_b_id"],
                };
                graphFocus = {"a": fc["clause_a_id"], "b": fc["clause_b_id"]};
                selectedClause = fc["clause_a_id"];
            }
        }
        seeded = True;
    }

    def handle_issue(issue: dict) -> None {
        activeIssue = issue;
        railMode = "overview";
        if issue["clauseAId"] {
            selectedClause = issue["clauseAId"];
            graphFocus = {"a": issue["clauseAId"], "b": issue["clauseBId"]};
        }
    }

    def handle_node(id: str) -> None {
        selectedClause = id;
        railMode = "clause";
        graphFocus = None;
    }

    story = buildStory(results);
    clauses = results["clauses"];
    if not clauses {
        clauses = [];
    }
    contras = results["contradictions"];
    if not contras {
        contras = [];
    }
    issues = story["issues"];
    if not issues {
        issues = [];
    }
    activeId = "";
    if activeIssue {
        activeId = activeIssue["id"];
        if not activeId {
            activeId = "";
        }
    }
    title = results["title"];
    if not title {
        title = "Contract analysis";
    }
    graph_data = results["graph_data"];
    if not graph_data {
        graph_data = {};
    }
    audit_log = results["audit_log"];
    if not audit_log {
        audit_log = [];
    }

    return
        <motion.div className="command-center" initial={{"opacity": 0}} animate={{"opacity": 1}}>
            <div className="intel-toolbar">
                <div>
                    <span className="eyebrow">Matter · {caseId}</span>
                    <h2>{title}</h2>
                    <p className="muted">
                        Traversal complete · {len(clauses)} clauses · audit trail saved
                    </p>
                </div>
                <div className="intel-actions">
                    <button type="button" className="btn-ghost">
                        <Download size={14} /> Export brief
                    </button>
                    <button type="button" className="btn-secondary" onClick={onRestart}>
                        <RefreshCw size={14} /> New matter
                    </button>
                </div>
            </div>
            <VerdictCard story={story} results={results} caseId={caseId} timeSavedMin={timeSavedMin} />
            <StoryBanner story={story} />
            <IssueSpotlight issues={issues} activeId={activeId} onSelect={handle_issue} />
            <div className="intel-bento">
                <div className="graph-panel panel">
                    <div className="graph-panel-head">
                        <div>
                            <h3>Clause knowledge graph</h3>
                            <span className="muted">Drag nodes · crimson edges = contradictions</span>
                        </div>
                        <span className="badge-meta">
                            {len(clauses)} nodes · {len(contras)} conflicts
                        </span>
                    </div>
                    <ForceGraph
                        graphData={graph_data}
                        clauses={clauses}
                        contradictions={contras}
                        selectedId={selectedClause}
                        highlightPair={graphFocus}
                        onSelect={handle_node}
                    />
                </div>
                <FindingRail
                    mode={railMode}
                    onMode={lambda m: str { railMode = m; }}
                    results={results}
                    selectedClause={selectedClause}
                    selectedIssue={activeIssue}
                    story={story}
                />
            </div>
            <AgentTimeline auditLog={audit_log} />
            <JacCodePeek defaultAgent="contradiction" />
        </motion.div>;
}
