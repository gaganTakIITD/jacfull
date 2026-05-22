"""LegalForge UI constants (agents without icon — use AgentIcon by key)."""

glob AGENTS = [
    {
        "key": "parser",
        "name": "Parser",
        "color": "#60a5fa",
        "role": "Builds the clause knowledge graph",
        "running": "Walking contract text and spawning clause nodes…",
        "file": "agents/parser.jac",
        "walker": "parser_walker",
    },
    {
        "key": "contradiction",
        "name": "Contradictions",
        "color": "#ef4444",
        "role": "Adversarial pairwise clause analysis",
        "running": "Comparing every clause pair for conflicts…",
        "file": "agents/contradiction.jac",
        "walker": "contradiction_walker",
    },
    {
        "key": "compliance",
        "name": "Compliance",
        "color": "#a78bfa",
        "role": "Statute and regulation checker",
        "running": "Cross-referencing UCC, GDPR, CCPA, SOX…",
        "file": "agents/compliance.jac",
        "walker": "compliance_walker",
    },
    {
        "key": "risk",
        "name": "Risk Scorer",
        "color": "#f59e0b",
        "role": "Weighted rubric per clause",
        "running": "Scoring exposure on every clause…",
        "file": "agents/risk.jac",
        "walker": "risk_walker",
    },
    {
        "key": "negotiation",
        "name": "Negotiation",
        "color": "#10b981",
        "role": "Proposer–critic clause rewriting",
        "running": "Drafting safer alternative language…",
        "file": "agents/negotiation.jac",
        "walker": "negotiation_walker",
    },
    {
        "key": "report",
        "name": "Report",
        "color": "#a1a1aa",
        "role": "Executive audit summary",
        "running": "Synthesizing C-suite report…",
        "file": "agents/report.jac",
        "walker": "report_walker",
    },
];

glob PERSONAS = [
    {
        "id": "buyer",
        "label": "In-house counsel",
        "sub": "reviewing a vendor agreement",
        "aim": "Cap exposure · kill renewal traps",
    },
    {
        "id": "seller",
        "label": "Seller / GTM lead",
        "sub": "shipping the master agreement",
        "aim": "Protect IP · accelerate close",
    },
    {
        "id": "neutral",
        "label": "M&A diligence",
        "sub": "pre-close document review",
        "aim": "Surface every conflict · fast",
    },
];

glob WALKER_BY_FINDING = {
    "contradiction": "contradiction_walker",
    "compliance": "compliance_walker",
    "risk": "risk_walker",
};

glob SAMPLES = [
    {
        "id": "nda",
        "name": "Mutual NDA",
        "parties": "Acme Corp × your startup",
        "tag": "Liability cap trap",
        "trap": "§5.2 caps your liability at $10K — but §6.1 indemnification has no cap. Sign this and you eat unlimited downside.",
        "highlight": "direct",
        "defaultValue": 50000,
        "valueLabel": "$50K typical exposure",
    },
    {
        "id": "saas",
        "name": "Vendor SaaS Agreement",
        "parties": "CloudForge × your startup",
        "tag": "GDPR violations",
        "trap": "Their data-processing terms quietly conflict with retention and subprocessor rules. Auto-renews for 24 months.",
        "highlight": "compliance",
        "defaultValue": 250000,
        "valueLabel": "$250K annual contract",
    },
    {
        "id": "ma",
        "name": "M&A Term Sheet ($50M)",
        "parties": "Strategic acquirer × you",
        "tag": "Non-compete trap",
        "trap": "Non-compete scope is unconscionable for the deal size. Sign as-is and you can't work in your industry for 5 years.",
        "highlight": "risk",
        "defaultValue": 50000000,
        "valueLabel": "$50M deal value",
    },
];

glob MACRO_FLOW = [
    {"title": "Drop in", "desc": "Paste any contract"},
    {"title": "Forge graph", "desc": "Jac builds clause network"},
    {"title": "Swarm hunts", "desc": "Six walkers traverse"},
    {"title": "Verdict", "desc": "Walk · Negotiate · Sign"},
];

glob PHASES = [
    {"id": "intake", "label": "Drop the contract"},
    {"id": "swarm", "label": "Walker swarm hunts"},
    {"id": "intel", "label": "Verdict · before you sign"},
];

glob JUDGE_STEPS = [
    {
        "phase": "landing",
        "title": "What you are looking at",
        "body": "Six Jac walkers traverse a clause graph in parallel — each one is a small program with a single job. The animation in the hero is the actual swarm shape we run.",
    },
    {
        "phase": "intake",
        "title": "Step 1 · Drop the contract",
        "body": "Pick a curated sample with a deliberate trap, or paste any agreement. The Parser walker turns it into a node-per-clause graph in under a second.",
    },
    {
        "phase": "swarm",
        "title": "Step 2 · Watch the swarm",
        "body": "Each walker spawns at root, traverses clause nodes it cares about, and writes findings back to the graph. The console below is the live trace.",
    },
    {
        "phase": "intel",
        "title": "Step 3 · Read the verdict",
        "body": "Forge stamps NEGOTIATE, REVIEW, or SIGN-READY. Every finding is attributable to a walker — click any node to see who said what.",
    },
];

def:pub agent_by_key(key: str) -> dict {
    for a in AGENTS {
        if a["key"] == key {
            return a;
        }
    }
    return {};
}

def:pub getAgents() -> list {
    return AGENTS;
}

def:pub getPersonas() -> list {
    return PERSONAS;
}

def:pub getWalkerByFinding() -> dict {
    return WALKER_BY_FINDING;
}

def:pub getSamples() -> list {
    return SAMPLES;
}

def:pub getMacroFlow() -> list {
    return MACRO_FLOW;
}

def:pub getPhases() -> list {
    return PHASES;
}

def:pub getJudgeSteps() -> list {
    return JUDGE_STEPS;
}
