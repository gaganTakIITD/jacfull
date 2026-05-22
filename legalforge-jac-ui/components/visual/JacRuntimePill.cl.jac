cl import from "framer-motion" { motion }

def:pub JacRuntimePill(phase: any = "idle") -> JsxElement {
    dotClass = "dot-pulse";
    label = "Jac runtime ready";
    if phase == "swarm" {
        dotClass = "dot-pulse warn";
        label = "Walkers traversing";
    } elif phase == "intel" {
        dotClass = "dot-pulse good";
        label = "Graph intelligence ready";
    }

    return
        <motion.span
            className="runtime-pill"
            initial={{"opacity": 0, "x": 8}}
            animate={{"opacity": 1, "x": 0}}
            transition={{"duration": 0.4}}
        >
            <span className={dotClass} />
            <span className="rt-label">{label}</span>
            <span className="rt-mono">jac · v0.1</span>
        </motion.span>;
}
