cl import from "framer-motion" { motion }
cl import from "lucide-react" { Play, FileText, ChevronRight, AlertCircle, Sparkles, Briefcase }
cl import from ...lib.constants { getSamples, getPersonas }
cl import from ..visual.CaseFile { CaseFile, makeCaseId }

def find_sample(sample_id: any, samples: list) -> dict {
    for s in samples {
        if s["id"] == sample_id {
            return s;
        }
    }
    return {};
}

def find_persona(perspective: str, personas: list) -> dict {
    for p in personas {
        if p["id"] == perspective {
            return p;
        }
    }
    return personas[0];
}

def word_count(text: str) -> int {
    t = text.strip();
    if not t {
        return 0;
    }
    parts = t.split();
    return len(parts);
}

def persona_card(p: dict, i: int, perspective: str, onPerspective: any) -> JsxElement {
    cls = "persona-card panel selected" if perspective == p["id"] else "persona-card panel";
    return
        <motion.button
            key={p["id"]}
            type="button"
            className={cls}
            onClick={lambda { onPerspective(p["id"]); }}
            initial={{"opacity": 0, "y": 10}}
            animate={{"opacity": 1, "y": 0}}
            transition={{"delay": i * 0.05}}
        >
            <strong>{p["label"]}</strong>
            <span className="persona-sub">{p["sub"]}</span>
            <span className="persona-aim mono">→ {p["aim"]}</span>
        </motion.button>;
}

def sample_tile(s: dict, i: int, sample: any, onSelectSample: any) -> JsxElement {
    cls = "sample-tile panel selected" if sample == s["id"] else "sample-tile panel";
    valueBlock = <span />;
    if s["valueLabel"] {
        valueBlock = <span className="sample-value mono">{s["valueLabel"]}</span>;
    }
    return
        <motion.button
            key={s["id"]}
            type="button"
            className={cls}
            onClick={lambda { onSelectSample(s["id"]); }}
            initial={{"opacity": 0, "y": 12}}
            animate={{"opacity": 1, "y": 0}}
            transition={{"delay": i * 0.05}}
            whileHover={{"y": -3}}
        >
            <div className="sample-tile-top">
                <FileText size={18} />
                <span className={"pill pill-" + s["highlight"]}>{s["tag"]}</span>
            </div>
            <strong>{s["name"]}</strong>
            <span className="muted">{s["parties"]}</span>
            <p>{s["trap"]}</p>
            {valueBlock}
        </motion.button>;
}

def:pub IntakeStage(
    sample: any = None,
    text: str = "",
    title: str = "",
    jurisdiction: str = "US",
    perspective: str = "buyer",
    loadMsg: str = "",
    onSelectSample: any = None,
    onText: any = None,
    onTitle: any = None,
    onJurisdiction: any = None,
    onPerspective: any = None,
    onLaunch: any = None,
    canLaunch: bool = False,
    caseId: str = "",
) -> JsxElement {
    samples = getSamples();
    personas = getPersonas();
    selected = find_sample(sample, samples) if sample else {};
    wc = word_count(text);
    draftCaseId = caseId if caseId else makeCaseId();
    persona = find_persona(perspective, personas);
    matterTitle = title;
    if not matterTitle and selected {
        matterTitle = selected["name"];
    }
    if not matterTitle {
        matterTitle = "Untitled matter";
    }

    trapBlock = <span />;
    if selected {
        trapBlock =
            <motion.div
                className="trap-panel"
                initial={{"opacity": 0, "y": 8}}
                animate={{"opacity": 1, "y": 0}}
                key={selected["id"]}
            >
                <AlertCircle size={16} />
                <div>
                    <strong>Judge checkpoint · {selected["name"]}</strong>
                    <p>{selected["trap"]}</p>
                </div>
            </motion.div>;
    }

    wcBlock = <span className="word-count mono">{wc} words</span>;
    if loadMsg {
        wcBlock = <span className="hint">{loadMsg}</span>;
    }

    personaCards = [];
    for i in range(len(personas)) {
        personaCards.append(persona_card({"p": personas[i], "i": i, "perspective": perspective, "onPerspective": onPerspective}));
    }
    sampleTiles = [];
    for i in range(len(samples)) {
        sampleTiles.append(sample_tile({"s": samples[i], "i": i, "sample": sample, "onSelectSample": onSelectSample}));
    }

    return
        <motion.div
            className="intake-stage"
            initial={{"opacity": 0, "y": 16}}
            animate={{"opacity": 1, "y": 0}}
            exit={{"opacity": 0 }}
        >
            <header className="stage-header">
                <span className="eyebrow">Step 1 · Matter intake</span>
                <h2>Open the matter file</h2>
                <p>
                    Tell us who you are reviewing as. The Parser walker turns the contract into a clause graph
                    everything else runs on.
                </p>
            </header>
            <CaseFile
                caseId={draftCaseId}
                title={matterTitle}
                jurisdiction={jurisdiction}
                perspective={persona["label"]}
                status="Drafting"
            />
            <div className="persona-grid">
                <div className="persona-grid-head">
                    <Briefcase size={14} />
                    <span className="eyebrow">Reviewing as</span>
                </div>
                {personaCards}
            </div>
            <div className="intake-layout">
                <div className="intake-samples">
                    <div className="section-subhead">
                        <Sparkles size={14} />
                        <h3>Curated samples</h3>
                        <span className="muted">judges' favorite traps</span>
                    </div>
                    <div className="sample-grid">{sampleTiles}</div>
                    {trapBlock}
                </div>
                <div className="intake-editor panel">
                    <div className="editor-toolbar">
                        <div>
                            <h3>Contract body</h3>
                            <span className="muted">paste or load a sample — Jac handles the rest</span>
                        </div>
                        {wcBlock}
                    </div>
                    <textarea
                        value={text}
                        onChange={lambda e: any { onText(e.target.value); }}
                        placeholder="Paste full agreement text here…"
                        spellCheck={False}
                    />
                    <div className="editor-meta">
                        <input
                            value={title}
                            onChange={lambda e: any { onTitle(e.target.value); }}
                            placeholder="Matter title (e.g. Acme × TechStart NDA)"
                        />
                        <select
                            value={jurisdiction}
                            onChange={lambda e: any { onJurisdiction(e.target.value); }}
                        >
                            <option value="US">US jurisdiction</option>
                            <option value="UK">UK jurisdiction</option>
                            <option value="EU">EU jurisdiction</option>
                        </select>
                    </div>
                    <button
                        type="button"
                        className="btn-primary btn-launch"
                        disabled={not canLaunch}
                        onClick={onLaunch}
                    >
                        <Play size={18} fill="currentColor" />
                        Dispatch walker swarm
                        <ChevronRight size={18} />
                    </button>
                </div>
            </div>
        </motion.div>;
}
