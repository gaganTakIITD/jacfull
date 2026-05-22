glob JAC_SNIPPETS = {
    "contradiction": "walker walker_contradiction {\n    has clause_pairs: list = [];\n    has findings: list = [];\n\n    can compare with clause entry {\n        for sibling in here.connected_clauses() {\n            if conflicts(here.text, sibling.text) {\n                self.findings += [Contradiction(a=here, b=sibling)];\n            }\n        }\n    }\n\n    can report with exit { return self.findings; }\n}",
    "parser": "walker walker_parser {\n    has graph_root: contract_node;\n\n    can spawn with contract_text entry {\n        for clause in segment(here.text) {\n            spawn clause_node(id=clause.id, text=clause.body, risk_score=score(clause));\n        }\n    }\n}",
    "risk": "walker walker_risk {\n    can score with clause entry {\n        here.risk_score = weighted_rubric(severity(here.text), obligation_count(here), jurisdiction(here.contract));\n    }\n}",
};

def:pub tokenizeJac(src: str) -> list {
    keywords = {
        "walker", "has", "can", "with", "entry", "exit", "for", "in", "if", "spawn", "return", "self",
        "list", "str", "int", "float", "bool", "true", "false",
    };
    out = [];
    import re;
    pattern = re.compile(r'(\w+|#[^\n]*|"[^"]*"|\s+|.)');
    for tok in pattern.findall(src):
        if tok.startswith("#"):
            out.append({"k": "comment", "v": tok});
        elif tok.startswith('"'):
            out.append({"k": "string", "v": tok});
        elif tok in keywords:
            out.append({"k": "kw", "v": tok});
        elif re.match(r"^[A-Za-z_][A-Za-z0-9_]*$", tok):
            if tok[0].isupper():
                out.append({"k": "type", "v": tok});
            else:
                out.append({"k": "ident", "v": tok});
        elif tok.isspace():
            out.append({"k": "ws", "v": tok});
        else:
            out.append({"k": "punc", "v": tok});
    return out;
}

def:pub getJacSnippets() -> dict {
    return JAC_SNIPPETS;
}
