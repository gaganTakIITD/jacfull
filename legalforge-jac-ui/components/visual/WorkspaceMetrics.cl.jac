cl import from "framer-motion" { motion }
cl import from "lucide-react" { Network, Flame, AlertOctagon }

def count_status(agentStatus: dict, target: str) -> int {
    n = 0;
    for k in agentStatus {
        if agentStatus[k] == target {
            n = n + 1;
        }
    }
    return n;
}

def:pub WorkspaceMetrics(phase: str, agentStatus: dict = {}, results: any = None) -> JsxElement {
    walkersDone = count_status(agentStatus, "done");
    walkersRunning = count_status(agentStatus, "running");
    conflicts = 0;
    compliance = 0;
    if results {
        citems = results["contradictions"];
        if citems {
            conflicts = len(citems);
        }
        citems = results["compliance_issues"];
        if citems {
            compliance = len(citems);
        }
    }
    threats = conflicts + compliance;
    walkerLabel = "6 ready";
    if walkersRunning > 0 {
        walkerLabel = str(walkersRunning) + " live";
    } elif walkersDone > 0 {
        walkerLabel = str(walkersDone) + " done";
    }
    phaseLabel = "Awaiting contract";
    if phase == "swarm" {
        phaseLabel = "Traversing graph";
    } elif phase == "intel" {
        phaseLabel = "Verdict ready";
    }
    threatLabel = "standby";
    threatCls = "";
    if phase == "intel" {
        threatLabel = str(threats) + " caught";
        if threats > 0 {
            threatCls = "hot";
        }
    }
    return
        <motion.div
            className="workspace-metrics"
            initial={{"opacity": 0, "y": -6}}
            animate={{"opacity": 1, "y": 0}}
            transition={{"duration": 0.4}}
        >
            <div className="ws-metric">
                <Flame size={13} />
                <span>Walkers</span>
                <strong>{walkerLabel}</strong>
            </div>
            <div className="ws-metric">
                <Network size={13} />
                <span>Phase</span>
                <strong>{phaseLabel}</strong>
            </div>
            <div className="ws-metric">
                <AlertOctagon size={13} />
                <span>Threats</span>
                <strong className={threatCls}>{threatLabel}</strong>
            </div>
        </motion.div>;
}
