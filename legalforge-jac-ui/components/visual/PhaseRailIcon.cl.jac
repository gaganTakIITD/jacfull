cl import from "lucide-react" { Check, FileInput, Network, Gavel }

def:pub PhaseRailIcon(phaseId: str, done: bool, size: int = 14) -> JsxElement {
    if done {
        return <Check size={size} />;
    }
    if phaseId == "intake" {
        return <FileInput size={size} />;
    }
    if phaseId == "swarm" {
        return <Network size={size} />;
    }
    return <Gavel size={size} />;
}
