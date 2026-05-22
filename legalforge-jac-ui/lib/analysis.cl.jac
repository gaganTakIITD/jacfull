"""Analysis helpers for CommandCenter / showcase."""

def:pub riskLevel(score: float) -> str {
    if score >= 0.75 {
        return "critical";
    }
    if score >= 0.5 {
        return "high";
    }
    if score >= 0.25 {
        return "medium";
    }
    return "low";
}

def:pub avgRisk(clauses: list) -> float {
    if not clauses or len(clauses) == 0 {
        return 0.0;
    }
    total = 0.0;
    for c in clauses {
        rs = c["risk_score"];
        if not rs {
            rs = 0;
        }
        total += rs;
    }
    return total / len(clauses);
}

def:pub buildStory(results: dict) -> dict {
    if not results {
        return {};
    }
    contradictions = results["contradictions"];
    if not contradictions {
        contradictions = [];
    }
    compliance = results["compliance_issues"];
    if not compliance {
        compliance = [];
    }
    proposals = results["proposals"];
    if not proposals {
        proposals = [];
    }
    clauses = results["clauses"];
    if not clauses {
        clauses = [];
    }
    avg = avgRisk(clauses);

    topContra = contradictions[0] if len(contradictions) > 0 else None;
    topCompliance = compliance[0] if len(compliance) > 0 else None;

    headline = "Analysis complete";
    subhead = str(len(clauses)) + " clauses parsed across the knowledge graph.";
    severity = "high" if avg >= 0.5 else ("medium" if len(contradictions) > 0 else "low");

    if topContra {
        headline = (
            "Contradiction: §"
            + str(topContra["clause_a"])
            + " conflicts with §"
            + str(topContra["clause_b"])
        );
        subhead = topContra["description"];
        if not subhead {
            subhead = "Adversarial walker detected incompatible obligations.";
        }
        sev = topContra["severity"];
        severity = "high";
        if sev == "direct" {
            severity = "critical";
        } elif sev {
            severity = sev;
        }
    } elif topCompliance {
        headline = (
            "Compliance: §"
            + str(topCompliance["clause"])
            + " may violate "
            + str(topCompliance["statute"])
        );
        subhead = topCompliance["issue"];
        if not subhead {
            subhead = "Regulatory walker flagged a potential violation.";
        }
        severity = topCompliance["severity"];
        if not severity {
            severity = "high";
        }
    } elif avg >= 0.5 {
        headline = "Elevated contract risk detected";
        subhead = "Weighted rubric scores overall exposure at " + str(int(avg * 100)) + "%.";
        severity = "high";
    }

    issues = [];
    contra_limit = len(contradictions);
    if contra_limit > 4 {
        contra_limit = 4;
    }
    for i in range(contra_limit) {
        c = contradictions[i];
        issues.append(
            {
                "type": "contradiction",
                "id": str(c["clause_a"]) + "-" + str(c["clause_b"]),
                "title": "§" + str(c["clause_a"]) + " ↔ §" + str(c["clause_b"]),
                "body": c["description"],
                "severity": c["severity"],
                "clauseAId": c["clause_a_id"],
                "clauseBId": c["clause_b_id"],
            }
        );
    }
    comp_limit = len(compliance);
    if comp_limit > 2 {
        comp_limit = 2;
    }
    for i in range(comp_limit) {
        c = compliance[i];
        issues.append(
            {
                "type": "compliance",
                "id": "c-" + str(i),
                "title": "§" + str(c["clause"]) + " · " + str(c["statute"]),
                "body": c["issue"],
                "severity": c["severity"],
            }
        );
    }

    return {
        "headline": headline,
        "subhead": subhead,
        "severity": severity,
        "stats": {
            "clauses": len(clauses),
            "contradictions": len(contradictions),
            "compliance": len(compliance),
            "proposals": len(proposals),
            "riskPct": int(avg * 100),
        },
        "issues": issues,
    };
}

def:pub clauseById(clauses: list, id: str) -> dict {
    for c in clauses {
        if c["id"] == id {
            return c;
        }
    }
    return {};
}

def:pub contradictionsForClause(contradictions: list, clauseId: str) -> list {
    out = [];
    items = contradictions;
    if not items {
        items = [];
    }
    for c in items {
        if c["clause_a_id"] == clauseId or c["clause_b_id"] == clauseId {
            out.append(c);
        }
    }
    return out;
}
