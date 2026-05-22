cl import from "lucide-react" { Upload, Network, AlertTriangle, Sparkles }

def:pub MacroFlowIcon(stepTitle: str, size: int = 14) -> JsxElement {
    if stepTitle == "Drop in" {
        return <Upload size={size} />;
    }
    if stepTitle == "Forge graph" {
        return <Network size={size} />;
    }
    if stepTitle == "Swarm hunts" {
        return <AlertTriangle size={size} />;
    }
    if stepTitle == "Verdict" {
        return <Sparkles size={size} />;
    }
    return <span />;
}
