cl import from "framer-motion" { motion }
cl import from "lucide-react" { Check }
cl import from ...lib.constants { getPhases }

def phase_index(phase: str, phases: list) -> int {
    for i in range(len(phases)) {
        if phases[i]["id"] == phase {
            return i;
        }
    }
    return 0;
}

def ws_step(p: dict, i: int, idx: int, onPhase: any) -> JsxElement {
    done = i < idx;
    active = i == idx;
    clickable = i < idx;
    cls = "ws-step";
    if active {
        cls = cls + " active";
    }
    if done {
        cls = cls + " done";
    }
    dotContent = <span>{i + 1}</span>;
    if done {
        dotContent = <Check size={12} />;
    }
    onClick = None;
    if clickable and onPhase {
        pid = p["id"];
        onClick = lambda { onPhase(pid); };
    }
    return
        <button
            key={p["id"]}
            type="button"
            className={cls}
            disabled={not clickable}
            onClick={onClick}
        >
            <span className="ws-dot">{dotContent}</span>
            {p["label"]}
        </button>;
}

def:pub WorkflowStepper(phase: str, onPhase: any) -> JsxElement {
    phases = getPhases();
    idx = phase_index(phase, phases);
    steps = [];
    for i in range(len(phases)) {
        steps.append(ws_step({"p": phases[i], "i": i, "idx": idx, "onPhase": onPhase}));
    }
    return
        <motion.div className="workflow-stepper mobile-only" layout={True}>
            {steps}
        </motion.div>;
}
