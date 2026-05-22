cl import from "lucide-react" {
    Search,
    Zap,
    Scale,
    BarChart3,
    Handshake,
    FileText,
}

def:pub AgentIcon(agentKey: str, size: int = 20) -> JsxElement {
    if agentKey == "parser" {
        return <Search size={size} />;
    }
    if agentKey == "contradiction" {
        return <Zap size={size} />;
    }
    if agentKey == "compliance" {
        return <Scale size={size} />;
    }
    if agentKey == "risk" {
        return <BarChart3 size={size} />;
    }
    if agentKey == "negotiation" {
        return <Handshake size={size} />;
    }
    if agentKey == "report" {
        return <FileText size={size} />;
    }
    return <span />;
}
