cl import from "framer-motion" { motion, AnimatePresence }
cl import from "lucide-react" { Code2, ChevronDown }
cl import from ...lib.constants { getAgents }
cl import from ...lib.jac_code { getJacCode }
cl import from ..visual.AgentIcon { AgentIcon }

def agent_tile(a: dict, i: int, openKey: any, set_open: any) -> JsxElement {
    expanded = openKey == a["key"];
    cls = "agent-tile panel";
    if expanded {
        cls = cls + " expanded";
    }
    ctaLabel = "view";
    if expanded {
        ctaLabel = "hide";
    }
    chevStyle = {"transform": "none", "transition": "transform 0.2s"};
    if expanded {
        chevStyle = {"transform": "rotate(180deg)", "transition": "transform 0.2s"};
    }
    snippetBlock = <span />;
    if expanded {
        code = (getJacCode()[a["key"]] if getJacCode()[a["key"]] else "");
        snippetBlock =
            <motion.pre
                className="agent-jac-snippet"
                initial={{"height": 0, "opacity": 0}}
                animate={{"height": "auto", "opacity": 1}}
                exit={{"height": 0, "opacity": 0}}
                transition={{"duration": 0.25}}
            >
                <code>{code}</code>
            </motion.pre>;
    }
    num = "0" + str(i + 1);
    toggle = lambda {
        if expanded {
            set_open(None);
        } else {
            set_open(a["key"]);
        }
    };
    return
        <motion.article
            key={a["key"]}
            className={cls}
            initial={{"opacity": 0, "y": 16}}
            whileInView={{"opacity": 1, "y": 0}}
            viewport={{"once": True}}
            transition={{"delay": i * 0.04}}
            style={{"--agent-color": a["color"]}}
        >
            <button
                type="button"
                className="agent-tile-button"
                onClick={toggle}
                aria-expanded={expanded}
            >
                <div
                    className="agent-tile-icon"
                    style={{
                        "color": a["color"],
                        "background": a["color"] + "1f",
                        "borderColor": a["color"] + "55",
                    }}
                >
                    <AgentIcon agentKey={a["key"]} size={20} />
                </div>
                <div className="agent-tile-meta">
                    <span className="agent-num">{num}</span>
                    <h3>{a["name"]}</h3>
                </div>
                <p>{a["role"]}</p>
                <div className="agent-tile-foot">
                    <span className="agent-tile-tag mono">walker_{a["key"]}</span>
                    <span className="agent-tile-cta">
                        <Code2 size={12} /> {ctaLabel} jac
                        <ChevronDown size={12} style={chevStyle} />
                    </span>
                </div>
            </button>
            <AnimatePresence initial={False}>{snippetBlock}</AnimatePresence>
        </motion.article>;
}

def:pub AgentTilesShowcase() -> JsxElement {
    has openKey: any = None;
    agents = getAgents();
    tiles = [];
    for i in range(len(agents)) {
        tiles.append(agent_tile({"a": agents[i], "i": i, "openKey": openKey, "set_open": lambda k: any { openKey = k; }}));
    }
    return <div className="agents-grid">{tiles}</div>;
}
