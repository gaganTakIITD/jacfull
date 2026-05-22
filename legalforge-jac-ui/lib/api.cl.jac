"""LegalForge API — Jac Cloud walkers at API_BASE."""

"""LegalForge backend (service.jac). Dev UI on :3000 calls :8000 directly (CORS enabled)."""
glob API_BASE = "http://127.0.0.1:8000";

async def safeJson(r: any, fallback: str) -> dict {
    text = await r.text();
    try {
        return JSON.parse(text);
    } except Exception {
        detail = fallback;
        if text {
            detail = text.slice(0, 240);
        }
        return {"detail": detail};
    }
}

def unwrap(d: any) -> any {
    if not d {
        return d;
    }
    reports = d["reports"];
    if not reports {
        return d;
    }
    if len(reports) == 0 {
        return d;
    }
    rich = [];
    for r in reports {
        if not r {
            continue;
        }
        if r["contradiction_result"] {
            rich.append(r);
            continue;
        }
        if r["graph_data"] {
            rich.append(r);
            continue;
        }
        if r["clauses"] and r["contradictions"] {
            rich.append(r);
        }
    }
    if len(rich) > 0 {
        return rich[len(rich) - 1];
    }
    complete = [];
    for r in reports {
        if r and r["status"] == "complete" {
            complete.append(r);
        }
    }
    if len(complete) > 0 {
        return complete[len(complete) - 1];
    }
    withClauses = [];
    for r in reports {
        if r and r["clauses"] {
            withClauses.append(r);
        }
    }
    if len(withClauses) > 0 {
        return withClauses[len(withClauses) - 1];
    }
    return reports[len(reports) - 1];
}

def explainErr(d: any, fallback: str) -> str {
    if not d {
        return fallback;
    }
    detail = d["detail"];
    if detail {
        return str(detail);
    }
    errs = d["errors"];
    if not errs {
        errs = [];
    }
    if len(errs) > 0 {
        return str(errs[0]).split("\n")[0];
    }
    err = d["error"];
    if err {
        return str(err);
    }
    return fallback;
}

async def:pub login(username: str, password: str) -> dict {
    r = await fetch(
        API_BASE + "/walker/login",
        {
            "method": "POST",
            "headers": {"Content-Type": "application/json"},
            "body": JSON.stringify({"username": username, "password": password}),
        },
    );
    d = await safeJson(r, "Authentication failed");
    if not r.ok {
        raise Exception(explainErr(d, "Authentication failed"));
    }
    inner = unwrap(d);
    authenticated = False;
    if inner {
        authenticated = inner["authenticated"];
    }
    if not inner or not authenticated {
        raise Exception(explainErr(inner, "Invalid credentials"));
    }
    return inner;
}

async def:pub fetchSample(id: str, token: str) -> dict {
    r = await fetch(
        API_BASE + "/walker/get_sample",
        {
            "method": "POST",
            "headers": {
                "Content-Type": "application/json",
                "Authorization": "Bearer " + token,
            },
            "body": JSON.stringify({"sample_id": id}),
        },
    );
    d = await safeJson(r, "Failed to load sample");
    if not r.ok {
        raise Exception(explainErr(d, "Failed to load sample"));
    }
    return unwrap(d);
}

async def:pub analyze(payload: dict, token: str) -> dict {
    controller = new(AbortController);
    tid = setTimeout(lambda { controller.abort(); }, 300000);
    body = {**payload, "token": token};
    r = await fetch(
        API_BASE + "/walker/analyze",
        {
            "method": "POST",
            "headers": {
                "Content-Type": "application/json",
                "Authorization": "Bearer " + token,
            },
            "body": JSON.stringify(body),
            "signal": controller.signal,
        },
    );
    clearTimeout(tid);
    d = await safeJson(
        r,
        "Analysis failed — run `jac serve service.jac` on port 8000.",
    );
    if not r.ok {
        hint = " (see jac serve terminal for stack trace)" if r.status == 500 else "";
        raise Exception(explainErr(d, "HTTP " + str(r.status)) + hint);
    }
    return unwrap(d);
}
