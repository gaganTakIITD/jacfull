"""Done-line messages per agent after analysis."""

def:pub agent_done_message(key: str, data: dict) -> str {
    if key == "parser" {
        clauses = [];
        if data {
            clauses = data["clauses"];
            if not clauses {
                clauses = [];
            }
        }
        return "Mapped " + str(len(clauses)) + " clauses into the graph";
    }
    if key == "contradiction" {
        items = [];
        if data {
            items = data["contradictions"];
            if not items {
                items = [];
            }
        }
        return "Found " + str(len(items)) + " contradictions";
    }
    if key == "compliance" {
        items = [];
        if data {
            items = data["compliance_issues"];
            if not items {
                items = [];
            }
        }
        return "Flagged " + str(len(items)) + " compliance issues";
    }
    if key == "risk" {
        cls = [];
        if data {
            cls = data["clauses"];
            if not cls {
                cls = [];
            }
        }
        if len(cls) == 0 {
            return "Overall contract risk: 0%";
        }
        total = 0.0;
        for c in cls {
            rs = c["risk_score"];
            if not rs {
                rs = 0;
            }
            total += rs;
        }
        avg = total / len(cls);
        return "Overall contract risk: " + str(int(avg * 100)) + "%";
    }
    if key == "negotiation" {
        items = [];
        if data {
            items = data["proposals"];
            if not items {
                items = [];
            }
        }
        return "Generated " + str(len(items)) + " negotiation proposals";
    }
    if key == "report" {
        return "Executive summary ready";
    }
    return "";
}
