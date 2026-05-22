cl import from "framer-motion" { motion }
cl import from "lucide-react" { Shield, ChevronLeft }
cl import from .Ambient { Ambient }

def:pub Login(onLogin: any, onBack: any, error: str = "") -> JsxElement {
    has username: str = "analyst";
    has password: str = "analyst123";
    has loading: bool = False;

    async def submit(e: any) -> None {
        e.preventDefault();
        loading = True;
        try {
            await onLogin(username, password);
        } except Exception {
            loading = False;
        }
    }

    submitLabel = "Lighting the forge…" if loading else "Enter workspace";
    errorBlock = <p className="form-error">{error}</p> if error else <span />;

    return
        <motion.div className="login-page" initial={{"opacity": 0}} animate={{"opacity": 1}}>
            <Ambient />
            <button type="button" className="login-back" onClick={onBack}>
                <ChevronLeft size={16} /> Back
            </button>
            <motion.div
                className="login-card panel"
                initial={{"y": 20, "opacity": 0}}
                animate={{"y": 0, "opacity": 1}}
            >
                <div className="brand-mark lg">
                    <Shield size={28} />
                </div>
                <h1>Step into the forge.</h1>
                <p className="login-sub">
                    Founder workspace · graph-native contract intelligence · audit trail saved on every run
                </p>
                <form className="login-form" onSubmit={submit}>
                    <label className="field">
                        <span>Username</span>
                        <input
                            value={username}
                            onChange={lambda e: any { username = e.target.value; }}
                            autoComplete="username"
                        />
                    </label>
                    <label className="field">
                        <span>Password</span>
                        <input
                            type="password"
                            value={password}
                            onChange={lambda e: any { password = e.target.value; }}
                            autoComplete="current-password"
                        />
                    </label>
                    {errorBlock}
                    <motion.button
                        type="submit"
                        className="btn-primary btn-full"
                        disabled={loading}
                        whileTap={{"scale": 0.98}}
                    >
                        {submitLabel}
                    </motion.button>
                </form>
                <p className="login-hint">
                    Demo: <code>analyst</code> / <code>analyst123</code>
                </p>
            </motion.div>
        </motion.div>;
}
