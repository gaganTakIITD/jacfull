cl import from "framer-motion" { motion }
cl import from "lucide-react" { ShieldAlert, ShieldCheck, Gavel, Stamp }

def derive_verdict(story: dict, results: dict) -> dict {
    stats = story["stats"];
    if not stats {
        stats = {};
    }
    risk = stats["riskPct"];
    if not risk {
        risk = 0;
    }
    conflicts = stats["contradictions"];
    if not conflicts {
        conflicts = 0;
    }
    compliance = stats["compliance"];
    if not compliance {
        compliance = 0;
    }
    proposals_list = results["proposals"];
    if not proposals_list {
        proposals_list = [];
    }
    proposals = len(proposals_list);

    if conflicts > 0 or risk >= 65 or compliance >= 2 {
        headline = "Risk exposure " + str(risk) + "% with " + str(compliance) + " compliance flags.";
        if conflicts > 0 {
            suffix = "s" if conflicts > 1 else "";
            headline = str(conflicts) + " direct contradiction" + suffix + " detected — signing creates exposure.";
        }
        action = "Manual negotiation required before counter-signature.";
        if proposals > 0 {
            ps = "s" if proposals > 1 else "";
            action = str(proposals) + " negotiation redline" + ps + " ready for counterparty.";
        }
        return {"label": "Negotiate", "tone": "high", "headline": headline, "action": action, "icon": "alert"};
    }
    if risk >= 35 or compliance >= 1 {
        return {
            "label": "Review",
            "tone": "medium",
            "headline": "Moderate exposure at " + str(risk) + "% — judgement call required.",
            "action": "Spot-check flagged clauses before sign-off.",
            "icon": "gavel",
        };
    }
    return {
        "label": "Sign",
        "tone": "low",
        "headline": "Risk exposure " + str(risk) + "% with no contradictions detected.",
        "action": "Clean to sign — full audit trail saved for legal.",
        "icon": "check",
    };
}

def verdict_icon(kind: str) -> JsxElement {
    if kind == "alert" {
        return <ShieldAlert size={28} strokeWidth={1.6} />;
    }
    if kind == "gavel" {
        return <Gavel size={28} strokeWidth={1.6} />;
    }
    return <ShieldCheck size={28} strokeWidth={1.6} />;
}

def:pub VerdictCard(story: dict, results: dict, caseId: str = "", timeSavedMin: any = None) -> JsxElement {
    if not story {
        return <span />;
    }
    v = derive_verdict(story, results);
    stats = story["stats"];
    if not stats {
        stats = {};
    }
    savedBlock = <span />;
    if timeSavedMin {
        savedBlock =
            <span className="time-saved">
                <strong>~{timeSavedMin}m</strong> saved vs manual review
            </span>;
    }

    return
        <motion.section
            className={"verdict-card panel verdict-" + v["tone"]}
            initial={{"opacity": 0, "y": 14}}
            animate={{"opacity": 1, "y": 0}}
            transition={{"duration": 0.5}}
        >
            <div className="verdict-stamp-block">
                <span className="verdict-eyebrow">
                    <Stamp size={12} /> Forge verdict · {caseId if caseId else "—"}
                </span>
                <motion.div
                    className="verdict-stamp"
                    initial={{"scale": 0.85, "opacity": 0, "rotate": -4}}
                    animate={{"scale": 1, "opacity": 1, "rotate": -2}}
                    transition={{"type": "spring", "stiffness": 180, "damping": 18, "delay": 0.15}}
                >
                    <div className="verdict-stamp-ring">{verdict_icon({"kind": v["icon"]})}</div>
                    <strong>{v["label"]}</strong>
                    <span className="verdict-stamp-sub">recommendation</span>
                </motion.div>
                <div className="verdict-score">
                    <span>Risk score</span>
                    <em>{(stats["riskPct"] if stats["riskPct"] else 0)}</em>
                    <small>%</small>
                </div>
            </div>
            <div className="verdict-body">
                <h2>{v["headline"]}</h2>
                <p>{v["action"]}</p>
                <div className="verdict-stats">
                    <span>
                        <strong>{(stats["clauses"] if stats["clauses"] else 0)}</strong> clauses parsed
                    </span>
                    <span>
                        <strong>{(stats["contradictions"] if stats["contradictions"] else 0)}</strong> contradictions
                    </span>
                    <span>
                        <strong>{(stats["compliance"] if stats["compliance"] else 0)}</strong> compliance flags
                    </span>
                    <span>
                        <strong>{(stats["proposals"] if stats["proposals"] else 0)}</strong> redlines drafted
                    </span>
                    {savedBlock}
                </div>
            </div>
        </motion.section>;
}
