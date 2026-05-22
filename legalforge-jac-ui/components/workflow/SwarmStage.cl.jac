cl import from "framer-motion" { motion }
cl import from "lucide-react" { Loader2, Check, Network }
cl import from ...lib.constants { getAgents, agent_by_key }
cl import from ..visual.AgentIcon { AgentIcon }
cl import from ..visual.WalkerSwarmCanvas { WalkerSwarmCanvas }
cl import from ..visual.JacConsole { JacConsole }

def find_running(agentStatus: dict, agents: list) -> dict {
    for a in agents {
        if (agentStatus[a["key"]] if agentStatus[a["key"]] else "") == "running" {
            return a;
        }
    }
    return {};
}

def count_done(agentStatus: dict, agents: list) -> int {
    n = 0;
    for a in agents {
        if (agentStatus[a["key"]] if agentStatus[a["key"]] else "") == "done" {
            n = n + 1;
        }
    }
    return n;
}

def feed_row(a: dict, i: int, agentStatus: dict, agentLogs: dict) -> JsxElement {
    st = (agentStatus[a["key"]] if agentStatus[a["key"]] else "");
    log = (agentLogs[a["key"]] if agentLogs[a["key"]] else "");
    iconBlock = <AgentIcon agentKey={a["key"]} size={16} />;
    if st == "running" {
        iconBlock = <Loader2 size={16} className="spin" />;
    } elif st == "done" {
        iconBlock = <Check size={16} />;
    }
    msg = "Queued";
    if log {
        msg = log;
    } elif st == "running" {
        msg = a["running"];
    } elif st == "done" {
        msg = a["role"];
    }
    pill = "idle";
    if st == "done" {
        pill = "done";
    } elif st == "running" {
        pill = "running";
    }
    return
        <motion.li
            key={a["key"]}
            className={"feed-row " + st}
            initial={{"opacity": 0, "x": -12}}
            animate={{"opacity": 1, "x": 0}}
            transition={{"delay": i * 0.04}}
        >
            <motion.div
                className="feed-icon"
                style={{"color": a["color"], "background": a["color"] + "14"}}
            >
                {iconBlock}
            </motion.div>
            <motion.div className="feed-body">
                <motion.div className="feed-top">
                    <strong>{a["name"]}</strong>
                    <span className="mono">walker_{a["key"]}</span>
                </motion.div>
                <p>{msg}</p>
            </motion.div>
            <motion.div className="feed-status-pill">{pill}</motion.div>
        </motion.li>;
}

def:pub SwarmStage(
    title: str = "",
    agentStatus: dict = {},
    agentLogs: dict = {},
    progress: int = 0,
) -> JsxElement {
    agents = getAgents();
    activeAgent = find_running(agentStatus, agents);
    completedCount = count_done(agentStatus, agents);
    activeName = (activeAgent["name"] if activeAgent["name"] else "Standby");
    activeColor = (activeAgent["color"] if activeAgent["color"] else "#94a3b8");
    titleLabel = title if title else "Contract";
    feed = [];
    for i in range(len(agents)) {
        feed.append(feed_row({"a": agents[i], "i": i, "agentStatus": agentStatus, "agentLogs": agentLogs}));
    }

    return
        <motion.div
            className="swarm-stage"
            initial={{"opacity": 0}}
            animate={{"opacity": 1}}
            exit={{"opacity": 0}}
        >
            <motion.div className="swarm-grid">
                <motion.div className="swarm-canvas-wrap panel">
                    <motion.div className="swarm-canvas-head">
                        <motion.div>
                            <span className="eyebrow">Live traversal</span>
                            <h2>{titleLabel}</h2>
                        </motion.div>
                        <motion.div className="swarm-canvas-meta">
                            <motion.div className="meta-stat">
                                <span>Walkers</span>
                                <strong>{completedCount}/{len(agents)}</strong>
                            </motion.div>
                            <motion.div className="meta-stat">
                                <span>Active</span>
                                <strong style={{"color": activeColor}}>{activeName}</strong>
                            </motion.div>
                            <motion.div className="meta-stat">
                                <span>Progress</span>
                                <strong>{progress}%</strong>
                            </motion.div>
                        </motion.div>
                    </motion.div>
                    <WalkerSwarmCanvas mode="active" walkerStatus={agentStatus} className="full" />
                    <motion.div className="swarm-progress-track">
                        <motion.div
                            className="swarm-progress-fill"
                            animate={{"width": str(progress) + "%"}}
                            transition={{"duration": 0.4}}
                        />
                    </motion.div>
                </motion.div>
                <motion.div className="swarm-feed panel">
                    <motion.div className="feed-header">
                        <Network size={16} />
                        <h3>Walker activity</h3>
                    </motion.div>
                    <ul className="agent-feed-list">{feed}</ul>
                </motion.div>
            </motion.div>
            <JacConsole agentStatus={agentStatus} />
        </motion.div>;
}
