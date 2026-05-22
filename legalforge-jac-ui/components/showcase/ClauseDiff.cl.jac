cl import from "framer-motion" { motion }

def tokenize(text: str) -> list {
    if not text {
        return [];
    }
    return text.split();
}

def diff_words(a: str, b: str) -> dict {
    aTok = tokenize(a);
    bTok = tokenize(b);
    bLower = [];
    for t in bTok {
        bLower.append(t.lower());
    }
    aLower = [];
    for t in aTok {
        aLower.append(t.lower());
    }
    removed = [];
    for i in range(len(aTok)) {
        tok = aTok[i];
        state = "same";
        if aLower[i] not in bLower {
            state = "removed";
        }
        removed.append({"text": tok, "state": state});
    }
    added = [];
    for i in range(len(bTok)) {
        tok = bTok[i];
        state = "same";
        if bLower[i] not in aLower {
            state = "added";
        }
        added.append({"text": tok, "state": state});
    }
    return {"removed": removed, "added": added};
}

def tok_span(tok: dict, i: int, kind: str) -> JsxElement {
    if kind == "removed" and tok["state"] == "removed" {
        return <span key={i} className="diff-removed">{tok["text"]}</span>;
    }
    if kind == "added" and tok["state"] == "added" {
        return <span key={i} className="diff-added">{tok["text"]}</span>;
    }
    return <span key={i}>{tok["text"]}</span>;
}

def:pub ClauseDiff(original: str = "", proposed: str = "") -> JsxElement {
    d = diff_words(original, proposed);
    removed = d["removed"];
    added = d["added"];
    remSpans = [];
    for i in range(len(removed)) {
        remSpans.append(tok_span({"tok": removed[i], "i": i, "kind": "removed"}));
    }
    addSpans = [];
    for i in range(len(added)) {
        addSpans.append(tok_span({"tok": added[i], "i": i, "kind": "added"}));
    }

    return
        <motion.div className="clause-diff" initial={{"opacity": 0}} animate={{"opacity": 1}}>
            <div className="diff-side diff-original">
                <span className="diff-label diff-label-bad">Original · counterparty</span>
                <p>{remSpans}</p>
            </div>
            <div className="diff-side diff-proposed">
                <span className="diff-label diff-label-good">Forge redline · safer</span>
                <p>{addSpans}</p>
            </div>
        </motion.div>;
}
