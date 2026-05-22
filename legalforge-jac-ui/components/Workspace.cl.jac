cl import from "framer-motion" { AnimatePresence }
cl import from "lucide-react" { Shield, LogOut }
cl import from .Ambient { Ambient }
cl import from .workflow.PhaseRail { PhaseRail }
cl import from .workflow.WorkflowStepper { WorkflowStepper }
cl import from .workflow.IntakeStage { IntakeStage }
cl import from .workflow.SwarmStage { SwarmStage }
cl import from .workflow.CommandCenter { CommandCenter }
cl import from .visual.JacRuntimePill { JacRuntimePill }
cl import from .visual.CaseFile { makeCaseId }
cl import from ..lib.constants { getAgents }
cl import from ..lib.api { fetchSample, analyze }
cl import from ..lib.agent_done { agent_done_message }
cl import from ..lib.timing { sleep }

def:pub Workspace(
    token: any,
    user: any,
    onLogout: any,
    initialSample: any = None,
    judgeMode: any = None,
    autoLaunch: bool = False,
    onToggleJudge: any = None,
    onPhaseChange: any = None,
) -> JsxElement {
    has phase: str = "intake";
    has sample: any = initialSample;
    has text: str = "";
    has title: str = "";
    has jurisdiction: str = "US";
    has perspective: str = "buyer";
    has loadMsg: str = "";
    has results: any = None;
    has agentStatus: dict = {};
    has agentLogs: dict = {};
    has swarmProgress: int = 0;
    has caseId: str = makeCaseId();
    has analysisStartedAt: any = None;
    has analysisDurationSec: any = None;

    async def loadSample(id: str) -> any {
        sample = id;
        loadMsg = "Loading sample…";
        loadedText = "";
        loadedTitle = "";
        try {
            d = await fetchSample(id, token);
            loadedText = d["text"];
            if not loadedText {
                loadedText = "";
            }
            loadedTitle = d["title"];
            if not loadedTitle {
                loadedTitle = "";
            }
            text = loadedText;
            title = loadedTitle;
            loadMsg = "";
        } except Exception as e {
            console.error(e);
            loadMsg = "Failed to load sample — is the backend running on port 8000?";
        }
        return {"text": loadedText, "title": loadedTitle};
    }

    timeSavedMin = None;
    clauses_for_time = [];
    if results {
        clauses_for_time = results["clauses"];
        if not clauses_for_time {
            clauses_for_time = [];
        }
    }
    if results and len(clauses_for_time) > 0 {
        baseline = 30 + len(clauses_for_time) * 6;
        actualMin = 1;
        if analysisDurationSec {
            actualMin = max(1, int(round(analysisDurationSec / 60)));
        }
        timeSavedMin = max(15, baseline - actualMin);
    }

    async def runAnalyze(textOverride: any = None, titleOverride: any = None) -> None {
        useText = text;
        if textOverride is not None {
            useText = textOverride;
        }
        useTitle = title;
        if titleOverride is not None {
            useTitle = titleOverride;
        }
        if not useText or not useText.strip() {
            return;
        }
        phase = "swarm";
        results = None;
        swarmProgress = 0;
        analysisStartedAt = Date.now();
        agents = getAgents();
        initStatus = {};
        initLogs = {};
        for a in agents {
            initStatus[a["key"]] = "pending";
            initLogs[a["key"]] = "Queued";
        }
        agentStatus = initStatus;
        agentLogs = initLogs;

        analysisPromise = analyze(
            {
                "contract_text": useText,
                "title": useTitle if useTitle else "Untitled",
                "jurisdiction": jurisdiction,
                "party_perspective": perspective,
            },
            token,
        );

        try {
            n = len(agents);
            for i in range(n) {
                a = agents[i];
                stRun = {};
                lgRun = {};
                for aa in agents {
                    k = aa["key"];
                    stRun[k] = agentStatus[k];
                    lgRun[k] = agentLogs[k];
                }
                stRun[a["key"]] = "running";
                lgRun[a["key"]] = a["running"];
                agentStatus = stRun;
                agentLogs = lgRun;
                swarmProgress = int(((i + 0.4) / n) * 100);
                await sleep(420);

                stDone = {};
                lgDone = {};
                for aa in agents {
                    k = aa["key"];
                    stDone[k] = agentStatus[k];
                    lgDone[k] = agentLogs[k];
                }
                stDone[a["key"]] = "done";
                agentStatus = stDone;
                agentLogs = lgDone;
                swarmProgress = int(((i + 1) / n) * 100);
                await sleep(140);
            }

            data = await analysisPromise;

            logs = {};
            for a in agents {
                logs[a["key"]] = agent_done_message(a["key"], data);
            }
            agentLogs = logs;
            results = data;
            started = analysisStartedAt if analysisStartedAt else Date.now();
            analysisDurationSec = int(round((Date.now() - started) / 1000));
            await sleep(450);
            phase = "intel";
            if onPhaseChange {
                onPhaseChange("intel");
            }
        } except Exception as e {
            alert("Analysis error: " + str(e));
            phase = "intake";
        }
    }

    async def bootstrapDemo() -> None {
        loaded = await loadSample(initialSample);
        if autoLaunch and loaded and loaded["text"] and loaded["text"].strip() {
            await sleep(1500);
            await runAnalyze(loaded["text"], loaded["title"]);
        }
    }

    can with [initialSample, token] entry {
        if initialSample and token {
            bootstrapDemo();
        }
    }

    def restart() -> None {
        phase = "intake";
        results = None;
        agentStatus = {};
        agentLogs = {};
        swarmProgress = 0;
        caseId = makeCaseId();
        analysisStartedAt = None;
        analysisDurationSec = None;
        if onPhaseChange {
            onPhaseChange("intake");
        }
    }

    def onWorkflowPhase(p: str) -> None {
        if p == "intake" {
            restart();
        }
        if p == "intel" and results {
            phase = "intel";
        }
    }

    userName = user["name"] if user else "";
    userRole = user["role"] if user else "";
    canLaunch = bool(text.strip());

    intakeBlock = <span />;
    swarmBlock = <span />;
    intelBlock = <span />;

    if phase == "intake" {
        intakeBlock =
            <IntakeStage
                key="intake"
                sample={sample}
                text={text}
                title={title}
                jurisdiction={jurisdiction}
                perspective={perspective}
                loadMsg={loadMsg}
                onSelectSample={loadSample}
                onText={lambda v: str { text = v; }}
                onTitle={lambda v: str { title = v; }}
                onJurisdiction={lambda v: str { jurisdiction = v; }}
                onPerspective={lambda v: str { perspective = v; }}
                onLaunch={lambda { runAnalyze(); }}
                canLaunch={canLaunch}
                caseId={caseId}
            />;
    }
    if phase == "swarm" {
        swarmBlock =
            <SwarmStage
                key="swarm"
                title={title}
                agentStatus={agentStatus}
                agentLogs={agentLogs}
                progress={swarmProgress}
                caseId={caseId}
            />;
    }
    if phase == "intel" and results {
        intelBlock =
            <CommandCenter
                key="intel"
                results={results}
                onRestart={restart}
                caseId={caseId}
                timeSavedMin={timeSavedMin}
            />;
    }

    return
        <div className="workspace">
            <Ambient />
            <header className="workspace-header">
                <div className="brand compact">
                    <div className="brand-mark sm">
                        <Shield size={16} />
                    </div>
                    <strong>
                        LegalForge <span>AI</span>
                    </strong>
                </div>
                <div className="header-mid">
                    <span className="case-tag mono">{caseId}</span>
                    <JacRuntimePill phase={phase} />
                </div>
                <div className="header-user">
                    <span>{userName}</span>
                    <span className="role-pill">{userRole}</span>
                    <button type="button" className="btn-ghost" onClick={onLogout}>
                        <LogOut size={14} /> Sign out
                    </button>
                </div>
            </header>
            <div className="workspace-grid">
                <PhaseRail phase={phase} />
                <main className="workspace-main">
                    <WorkflowStepper phase={phase} onPhase={onWorkflowPhase} />
                    <AnimatePresence mode="wait">
                        {intakeBlock}
                        {swarmBlock}
                        {intelBlock}
                    </AnimatePresence>
                </main>
            </div>
        </div>;
}
