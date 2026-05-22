cl import from "framer-motion" { motion, AnimatePresence }
cl import from "lucide-react" { X, ChevronRight, Compass }
cl import from ...lib.constants { getJudgeSteps }

def coach_tick(i: int, idx: int, steps: list) -> JsxElement {
    s = steps[i];
    cls = "coach-tick on" if i <= idx else "coach-tick";
    return <span key={s["phase"]} className={cls} />;
}

def:pub JudgeCoach(active: bool, phase: str, onDismiss: any) -> JsxElement {
    if not active {
        return <span />;
    }

    steps = getJudgeSteps();
    step = steps[0];
    idx = 0;
    for i in range(len(steps)) {
        if steps[i]["phase"] == phase {
            step = steps[i];
            idx = i;
            break;
        }
    }

    ticks = [];
    for i in range(len(steps)) {
        ticks.append(coach_tick({"i": i, "idx": idx, "steps": steps}));
    }

    return
        <AnimatePresence>
            <motion.aside
                key={phase}
                className="judge-coach"
                initial={{"opacity": 0, "y": 24, "scale": 0.96}}
                animate={{"opacity": 1, "y": 0, "scale": 1}}
                exit={{"opacity": 0, "y": 12}}
                transition={{"type": "spring", "stiffness": 220, "damping": 26}}
            >
                <motion.div className="coach-head">
                    <span className="coach-eyebrow">
                        <Compass size={12} /> Judge mode · step {idx + 1} of {len(steps)}
                    </span>
                    <button
                        type="button"
                        className="coach-close"
                        onClick={onDismiss}
                        aria-label="Exit judge mode"
                    >
                        <X size={14} />
                    </button>
                </motion.div>
                <h4>{step["title"]}</h4>
                <p>{step["body"]}</p>
                <motion.div className="coach-progress">{ticks}</motion.div>
                <motion.div className="coach-foot">
                    <span className="muted">
                        Press <kbd>Esc</kbd> to exit
                    </span>
                    <ChevronRight size={14} className="coach-arrow" />
                </motion.div>
            </motion.aside>
        </AnimatePresence>;
}
