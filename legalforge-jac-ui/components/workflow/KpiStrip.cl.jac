cl import from "framer-motion" { motion }
cl import from "lucide-react" {TrendingDown, TrendingUp, AlertTriangle}

def kpi_trend_icon(k: dict) -> any {
    if k["trend"] == "good" {
        return TrendingDown;
    }
    if k["trend"] == "warn" {
        return AlertTriangle;
    }
    delta = k["delta"];
    if not delta {
        delta = "";
    }
    if delta and delta.startswith("+") {
        return TrendingUp;
    }
    return None;
}

def kpi_cell(k: dict, i: int) -> JsxElement {
    trend = k["trend"];
    if not trend {
        trend = "";
    }
    cls = "kpi-cell";
    if trend {
        cls = cls + " trend-" + str(trend);
    }
    TrendIcon = kpi_trend_icon(k);
    delta_block = <span />;
    if k["delta"] {
        delta_block = <span className="kpi-delta">{k["delta"]}</span>;
    }
    icon_block = <span />;
    if TrendIcon {
        icon_block = <TrendIcon size={13} className="kpi-trend" />;
    }
    return
        <motion.div
            key={k["label"] if k["label"] else str(i)}
            className={cls}
            initial={{"opacity": 0, "y": 6}}
            animate={{"opacity": 1, "y": 0}}
            transition={{"delay": i * 0.05}}
        >
            <span className="kpi-label">{k["label"] if k["label"] else ""}</span>
            <div className="kpi-row">
                <strong>{k["value"] if k["value"] else ""}</strong>
                {delta_block}
                {icon_block}
            </div>
        </motion.div>;
}

def:pub KpiStrip(kpis: list) -> JsxElement {
    if not kpis or len(kpis) == 0 {
        return <span />;
    }
    cells = [];
    for i in range(len(kpis)) {
        cells.append(kpi_cell({"kpi": kpis[i], "i": i}));
    }
    return
        <motion.div
            className="kpi-strip"
            initial={{"opacity": 0, "y": -8}}
            animate={{"opacity": 1, "y": 0}}
        >
            {cells}
        </motion.div>;
}
