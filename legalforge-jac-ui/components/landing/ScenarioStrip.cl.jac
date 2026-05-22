cl import from "framer-motion" { motion }
cl import from "lucide-react" { FileText, Cloud, Landmark }
cl import from ...lib.constants { getSamples }

def sample_icon(sid: str) -> JsxElement {
    if sid == "saas" {
        return <Cloud size={20} />;
    }
    if sid == "ma" {
        return <Landmark size={20} />;
    }
    return <FileText size={20} />;
}

def scenario_card(s: dict, i: int, onPick: any) -> JsxElement {
    return
        <motion.button
            key={s["id"]}
            type="button"
            className="scenario-card panel"
            onClick={lambda { onPick(s["id"]); }}
            initial={{"opacity": 0, "y": 18}}
            whileInView={{"opacity": 1, "y": 0}}
            viewport={{"once": True}}
            transition={{"delay": i * 0.07}}
            whileHover={{"y": -5}}
        >
            <div className="scenario-head">
                <div className="scenario-icon">{sample_icon(s["id"])}</div>
                <span className={"pill pill-" + s["highlight"]}>{s["tag"]}</span>
            </div>
            <strong className="scenario-moment">{s["name"]}</strong>
            <span className="muted small">{s["parties"]}</span>
            <p>{s["trap"]}</p>
            <span className="scenario-cta">
                Forge this contract <span aria-hidden="true">→</span>
            </span>
        </motion.button>;
}

def:pub ScenarioStrip(onPick: any) -> JsxElement {
    samples = getSamples();
    cards = [];
    for i in range(len(samples)) {
        cards.append(scenario_card({"s": samples[i], "i": i, "onPick": onPick}));
    }
    return
        <section className="scenario-strip">
            <div className="section-head left">
                <span className="eyebrow">Real moments</span>
                <h2>The contract on your desk right now</h2>
                <p className="muted">
                    Three scenarios every founder hits. Pick one — the swarm runs live with the deliberate
                    traps preserved so judges can verify each finding.
                </p>
            </div>
            <div className="scenario-grid">{cards}</div>
        </section>;
}
