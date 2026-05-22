cl import from "framer-motion" { motion }
cl import from "lucide-react" { AlertTriangle, Shield }

def metric_cell(k: str, v: any) -> JsxElement {
    return
        <motion.div key={k}>
            <dt>{k}</dt>
            <dd>{v}</dd>
        </motion.div>;
}

def:pub StoryBanner(story: dict) -> JsxElement {
    if not story {
        return <span />;
    }
    sev = story["severity"];
    if not sev {
        sev = "medium";
    }
    hot = sev == "critical" or sev == "high" or sev == "direct";
    stats = story["stats"];
    if not stats {
        stats = {};
    }
    iconBlock = <Shield size={26} />;
    iconClass = "story-icon";
    if hot {
        iconBlock = <AlertTriangle size={26} />;
        iconClass = "story-icon hot";
    }
    clauses_n = stats["clauses"];
    if not clauses_n {
        clauses_n = 0;
    }
    contra_n = stats["contradictions"];
    if not contra_n {
        contra_n = 0;
    }
    comp_n = stats["compliance"];
    if not comp_n {
        comp_n = 0;
    }
    risk_n = stats["riskPct"];
    if not risk_n {
        risk_n = 0;
    }
    metrics = [
        metric_cell({"k": "Clauses", "v": clauses_n}),
        metric_cell({"k": "Conflicts", "v": contra_n}),
        metric_cell({"k": "Compliance", "v": comp_n}),
        metric_cell({"k": "Risk", "v": str(risk_n) + "%"}),
    ];

    return
        <motion.article className={"story-banner panel sev-" + sev} layout={True}>
            <motion.div className={iconClass}>{iconBlock}</motion.div>
            <motion.div className="story-copy">
                <span className="eyebrow">Primary finding</span>
                <h2>{story["headline"] if story["headline"] else ""}</h2>
                <p>{story["subhead"] if story["subhead"] else ""}</p>
            </motion.div>
            <motion.dl className="story-metrics">{metrics}</motion.dl>
        </motion.article>;
}
