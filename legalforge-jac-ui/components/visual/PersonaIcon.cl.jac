cl import from "lucide-react" { Briefcase, TrendingUp, Scale }

def:pub PersonaIcon(personaId: str, size: int = 14) -> JsxElement {
    if personaId == "seller" {
        return <TrendingUp size={size} />;
    }
    if personaId == "neutral" {
        return <Scale size={size} />;
    }
    return <Briefcase size={size} />;
}
