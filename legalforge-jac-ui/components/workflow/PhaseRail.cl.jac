cl import from "framer-motion" { motion }
cl import from ...lib.constants { getPhases }
cl import from ..visual.PhaseRailIcon { PhaseRailIcon }

glob PHASE_DESC = {
    "intake": "Paste contract text or pick a curated sample.",
    "swarm": "Six Jac walkers — Reader, Litigator, Regulator, Underwriter, Negotiator, Counsel.",
    "intel": "Plain-English verdict, stakes, and counter-language to send back.",
};

def phase_index(phase: str, phases: list) -> int {
    for i in range(len(phases)) {
        if phases[i]["id"] == phase {
            return i;
        }
    }
    return 0;
}

def phase_item(p: dict, i: int, idx: int) -> JsxElement {
    done = i < idx;
    active = i == idx;
    cls = "phase-item";
    if active {
        cls = cls + " active";
    }
    if done {
        cls = cls + " done";
    }
    return
        <motion.div key={p["id"]} className={cls} layout={True}>
            <span className="phase-marker">
                <PhaseRailIcon phaseId={p["id"]} done={done} size={14} />
            </span>
            <motion.div>
                <strong>{p["label"]}</strong>
                <span>{PHASE_DESC[p["id"]]}</span>
            </motion.div>
        </motion.div>;
}

def:pub PhaseRail(phase: str) -> JsxElement {
    phases = getPhases();
    idx = phase_index(phase, phases);
    items = [];
    for i in range(len(phases)) {
        items.append(phase_item({"p": phases[i], "i": i, "idx": idx}));
    }
    return
        <aside className="phase-rail">
            <p className="phase-rail-title">Workflow</p>
            {items}
            <motion.div className="phase-rail-footer">
                <span className="mono">jac · v0.1</span>
                <span>graph-native</span>
            </motion.div>
        </aside>;
}
