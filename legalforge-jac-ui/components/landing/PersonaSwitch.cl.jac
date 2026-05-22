cl import from "framer-motion" { motion, AnimatePresence }
cl import from ...lib.constants { getPersonas }

def find_persona(pid: str, personas: list) -> dict {
    for p in personas {
        if p["id"] == pid {
            return p;
        }
    }
    return personas[0];
}

def:pub PersonaSwitch(persona: str, onChange: any) -> JsxElement {
    personas = getPersonas();
    active = find_persona(persona, personas);
    pills = [];
    for p in personas {
        cls = "persona-pill";
        if persona == p["id"] {
            cls = cls + " active";
        }
        pills.append(
            <button
                key={p["id"]}
                type="button"
                className={cls}
                onClick={lambda { onChange(p["id"]); }}
            >
                {p["label"]}
            </button>
        );
    }
    tagline = active["aim"];
    return
        <div className="persona-switch">
            <div className="persona-label">I am a</div>
            <div className="persona-toggle">{pills}</div>
            <AnimatePresence mode="wait">
                <motion.p
                    key={active["id"]}
                    className="persona-tagline serif"
                    initial={{"opacity": 0, "y": 4}}
                    animate={{"opacity": 1, "y": 0}}
                    exit={{"opacity": 0, "y": -4}}
                    transition={{"duration": 0.3}}
                >
                    {tagline}
                </motion.p>
            </AnimatePresence>
        </div>;
}
