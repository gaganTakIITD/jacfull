cl import from "framer-motion" { motion, AnimatePresence }
cl import from "lucide-react" { ChevronDown, Check }
cl import from ...lib.constants { getPersonas }
cl import from .PersonaIcon { PersonaIcon }

def find_persona(pid: str, personas: list) -> dict {
    for p in personas {
        if p["id"] == pid {
            return p;
        }
    }
    return personas[0];
}

def:pub PersonaSwitcher(value: str, onChange: any) -> JsxElement {
    has open: bool = False;
    personas = getPersonas();
    active = find_persona(value, personas);
    menuBlock = <span />;
    if open {
        options = [];
        for p in personas {
            isActive = p["id"] == value;
            optCls = "persona-option";
            if isActive {
                optCls = optCls + " active";
            }
            checkMark = <span />;
            if isActive {
                checkMark = <Check size={14} className="persona-check" />;
            }
            options.append(
                <button
                    key={p["id"]}
                    type="button"
                    className={optCls}
                    onClick={lambda { onChange(p["id"]); open = False; }}
                >
                    <span
                        className="persona-option-icon"
                        style={{"color": "#94a3b8", "background": "#94a3b818"}}
                    >
                        <PersonaIcon personaId={p["id"]} size={14} />
                    </span>
                    <span className="persona-option-text">
                        <strong>{p["label"]}</strong>
                        <span>{p["sub"]}</span>
                    </span>
                    {checkMark}
                </button>
            );
        }
        menuBlock =
            <>
                <button
                    type="button"
                    className="persona-backdrop"
                    onClick={lambda { open = False; }}
                    aria-label="Close"
                />
                <motion.div
                    className="persona-menu"
                    initial={{"opacity": 0, "y": -6, "scale": 0.97}}
                    animate={{"opacity": 1, "y": 0, "scale": 1}}
                    exit={{"opacity": 0, "y": -6, "scale": 0.97}}
                    transition={{"duration": 0.18}}
                >
                    <span className="persona-menu-title">Working as</span>
                    {options}
                </motion.div>
            </>;
    }
    chevCls = "";
    if open {
        chevCls = "rot";
    }
    return
        <div className="persona-switcher">
            <button
                type="button"
                className="persona-trigger"
                onClick={lambda { open = not open; }}
                aria-expanded={open}
            >
                <span
                    className="persona-trigger-icon"
                    style={{"color": "#94a3b8", "background": "#94a3b818"}}
                >
                    <PersonaIcon personaId={active["id"]} size={14} />
                </span>
                <span className="persona-trigger-name">{active["label"]}</span>
                <ChevronDown size={14} className={chevCls} />
            </button>
            <AnimatePresence>{menuBlock}</AnimatePresence>
        </div>;
}
