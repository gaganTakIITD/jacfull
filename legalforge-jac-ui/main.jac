"""LegalForge AI — pure jac-client entry (no react-src)."""

to cl:

cl import "./styles/index.css";
cl import "./styles/app.css";
cl import from .components.Landing { Landing }
cl import from .components.Login { Login }
cl import from .components.Workspace { Workspace }
cl import from .components.visual.JudgeCoach { JudgeCoach }
cl import from .lib.api { login }

def:pub app -> JsxElement {
    has view: str = "landing";
    has token: any = None;
    has user: any = None;
    has error: str = "";
    has demoSample: any = None;
    has judgeMode: bool = False;
    has phase: str = "landing";

    if document.title != "LegalForge AI" {
        document.title = "LegalForge AI";
    }

    async def doLogin(username: str, password: str) -> None {
        error = "";
        d = await login(username, password);
        token = d["token"];
        user = {"name": d["name"], "role": d["role"]};
        view = "app";
    }

    async def quickDemo() -> None {
        demoSample = "nda";
        judgeMode = True;
        try {
            await doLogin("analyst", "analyst123");
        } except Exception as ex {
            view = "login";
            error = str(ex);
        }
    }

    coachPhase = "landing";
    if view == "login" {
        coachPhase = "landing";
    } elif view == "app" {
        coachPhase = phase;
    }

    landingBlock = <span />;
    loginBlock = <span />;
    appBlock = <span />;

    if view == "landing" {
        landingBlock =
            <Landing
                onStart={lambda { view = "login"; }}
                onDemo={quickDemo}
                onJudgeMode={quickDemo}
            />;
    }
    if view == "login" {
        loginBlock =
            <Login
                onLogin={doLogin}
                onBack={lambda { view = "landing"; error = ""; }}
                error={error}
            />;
    }
    if view == "app" {
        appBlock =
            <Workspace
                token={token}
                user={user}
                initialSample={demoSample}
                judgeMode={judgeMode}
                autoLaunch={judgeMode}
                onToggleJudge={lambda { judgeMode = not judgeMode; }}
                onPhaseChange={lambda p: str { phase = p; }}
                onLogout={lambda {
                    token = None;
                    user = None;
                    view = "landing";
                    judgeMode = False;
                    demoSample = None;
                }}
            />;
    }

    return
        <>
            {landingBlock}
            {loginBlock}
            {appBlock}
            <JudgeCoach
                active={judgeMode}
                phase={coachPhase}
                onDismiss={lambda { judgeMode = False; }}
            />
        </>;
}
