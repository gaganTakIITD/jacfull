cl import from "framer-motion" { motion }
cl import from ...lib.constants { getAgents }

glob RADIUS: float = 38.0;
glob CENTER: dict = {"x": 50.0, "y": 50.0};
glob CLAUSE_LABELS: list = [
    "Liability §5.2",
    "Indemnity §6.1",
    "Term §3",
    "IP §8",
    "Data §11",
    "Termination §14",
];

def node_pos(i: int, total: int) -> dict {
    angle = (float(i) / float(total)) * 3.14159265 * 2.0 - 3.14159265 / 2.0;
    return {
        "x": CENTER["x"] + Math.cos(angle) * RADIUS,
        "y": CENTER["y"] + Math.sin(angle) * RADIUS,
    };
}

def build_clauses() -> list {
    out = [];
    n = len(CLAUSE_LABELS);
    for i in range(n) {
        pos = node_pos(i, n);
        out.append({
            "id": i,
            "label": CLAUSE_LABELS[i],
            "risk": i == 0 or i == 1 or i == 4,
            "x": pos["x"],
            "y": pos["y"],
        });
    }
    return out;
}

def walker_opacity(mode: str, status: str) -> float {
    if mode == "idle" {
        return 0.85;
    }
    if status == "done" {
        return 0.5;
    }
    if status == "running" {
        return 1.0;
    }
    return 0.3;
}

def walker_dot(
    agent: dict,
    i: int,
    mode: str,
    walkerStatus: dict,
    clauses: list,
) -> JsxElement {
    status = (walkerStatus[agent["key"]] if walkerStatus[agent["key"]] else "");
    r = 1.6 if status == "running" else 1.2;
    target = clauses[i % len(clauses)];
    duration = 2.2 if mode == "active" else 4.5;
    return
        <motion.circle
            key={"walker-" + agent["key"]}
            r={r}
            fill={agent["color"]}
            stroke="rgba(255,255,255,0.85)"
            strokeWidth="0.25"
            initial={{"cx": CENTER["x"], "cy": CENTER["y"], "opacity": 0}}
            animate={{
                "cx": [CENTER["x"], target["x"], CENTER["x"]],
                "cy": [CENTER["y"], target["y"], CENTER["y"]],
                "opacity": walker_opacity(mode, status),
            }}
            transition={{
                "duration": duration,
                "repeat": Infinity,
                "delay": i * 0.35,
                "ease": "easeInOut",
            }}
            style={{"filter": "drop-shadow(0 0 1.2px " + agent["color"] + ")"}}
        />;
}

def conflict_line(i: int, pair: list, clauses: list) -> JsxElement {
    a = pair[0];
    b = pair[1];
    return
        <motion.line
            key={"conflict-" + str(i)}
            x1={clauses[a]["x"]}
            y1={clauses[a]["y"]}
            x2={clauses[b]["x"]}
            y2={clauses[b]["y"]}
            stroke="#ef4444"
            strokeWidth="0.6"
            strokeDasharray="1.4 0.9"
            initial={{"opacity": 0}}
            animate={{"opacity": [0.4, 0.95, 0.4]}}
            transition={{"duration": 2.2, "repeat": Infinity, "delay": i * 0.6}}
        />;
}

def clause_node_group(c: dict, i: int, showLabels: bool) -> JsxElement {
    riskGlow = <span />;
    if c["risk"] {
        riskGlow =
            <motion.circle
                cx={c["x"]}
                cy={c["y"]}
                r="6"
                fill="url(#riskGlow)"
                animate={{"opacity": [0.3, 0.75, 0.3]}}
                transition={{"duration": 2.4, "repeat": Infinity, "delay": i * 0.25}}
            />;
    }
    labelEl = <span />;
    if showLabels {
        labelEl =
            <text
                x={c["x"]}
                y={c["y"] - 4.5}
                textAnchor="middle"
                fontSize="2.2"
                fill="rgba(250,250,250,0.7)"
            >
                {c["label"]}
            </text>;
    }
    nodeR = 2.4 if c["risk"] else 2.0;
    fillColor = "#ef4444" if c["risk"] else "#60a5fa";
    strokeColor = "#fca5a5" if c["risk"] else "#93c5fd";
    return
        <g key={"node-" + str(c["id"])}>
            {riskGlow}
            <motion.circle
                cx={c["x"]}
                cy={c["y"]}
                r={nodeR}
                fill={fillColor}
                stroke={strokeColor}
                strokeWidth="0.4"
                initial={{"scale": 0}}
                animate={{"scale": 1}}
                transition={{"delay": 0.1 + i * 0.06, "type": "spring", "stiffness": 220}}
            />
            {labelEl}
        </g>;
}

def:pub WalkerSwarmCanvas(
    mode: str = "idle",
    walkerStatus: dict = {},
    className: str = "",
    showLabels: bool = False,
) -> JsxElement {
    has clauses: list = build_clauses();
    has conflict_edges: list = [[0, 1], [4, 5]];

    agents = getAgents();
    walker_dots = [];
    for i in range(len(agents)) {
        walker_dots.append(
            walker_dot({
                "agent": agents[i],
                "i": i,
                "mode": mode,
                "walkerStatus": walkerStatus,
                "clauses": clauses,
            })
        );
    }

    spoke_lines = [];
    for i in range(len(clauses)) {
        c = clauses[i];
        spoke_lines.append(
            <line
                key={"spoke-" + str(c["id"])}
                x1={CENTER["x"]}
                y1={CENTER["y"]}
                x2={c["x"]}
                y2={c["y"]}
                stroke="rgba(161,161,170,0.22)"
                strokeWidth="0.35"
            />
        );
    }

    conflict_lines = [];
    for i in range(len(conflict_edges)) {
        conflict_lines.append(
            conflict_line({"i": i, "pair": conflict_edges[i], "clauses": clauses})
        );
    }

    node_groups = [];
    for i in range(len(clauses)) {
        node_groups.append(clause_node_group({"c": clauses[i], "i": i, "showLabels": showLabels}));
    }

    return
        <div className={"walker-canvas " + mode + " " + className}>
            <svg viewBox="0 0 100 100" preserveAspectRatio="xMidYMid meet" className="walker-svg">
                <defs>
                    <radialGradient id="rootGlow" cx="50%" cy="50%" r="50%">
                        <stop offset="0%" stopColor="#10b981" stopOpacity="0.55" />
                        <stop offset="60%" stopColor="#10b981" stopOpacity="0.18" />
                        <stop offset="100%" stopColor="transparent" />
                    </radialGradient>
                    <radialGradient id="riskGlow" cx="50%" cy="50%" r="50%">
                        <stop offset="0%" stopColor="#ef4444" stopOpacity="0.4" />
                        <stop offset="100%" stopColor="transparent" />
                    </radialGradient>
                    <pattern id="dotGrid" width="6" height="6" patternUnits="userSpaceOnUse">
                        <circle cx="0.5" cy="0.5" r="0.4" fill="rgba(161,161,170,0.18)" />
                    </pattern>
                </defs>
                <rect x="0" y="0" width="100" height="100" fill="url(#dotGrid)" opacity="0.4" />
                <circle cx={CENTER["x"]} cy={CENTER["y"]} r="20" fill="url(#rootGlow)" />
                {spoke_lines}
                {conflict_lines}
                {node_groups}
                <motion.circle
                    cx={CENTER["x"]}
                    cy={CENTER["y"]}
                    r="4"
                    fill="#10b981"
                    stroke="#fafafa"
                    strokeWidth="0.5"
                    animate={{"scale": [1, 1.08, 1]}}
                    transition={{"duration": 2, "repeat": Infinity}}
                />
                <text
                    x={CENTER["x"]}
                    y={CENTER["y"] + 8.5}
                    textAnchor="middle"
                    fontSize="2.3"
                    fill="rgba(16,185,129,0.85)"
                    fontFamily="JetBrains Mono, monospace"
                    letterSpacing="0.2"
                >
                    CONTRACT
                </text>
                {walker_dots}
            </svg>
        </div>;
}
