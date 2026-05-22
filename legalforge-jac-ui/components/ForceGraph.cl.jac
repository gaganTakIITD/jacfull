cl import from "framer-motion" { motion }
cl import from ..lib.force_graph_canvas { mountForceGraph }

def:pub ForceGraph(
    graphData: any = None,
    clauses: list = [],
    contradictions: list = [],
    selectedId: str = "",
    highlightPair: any = None,
    onSelect: any = None,
) -> JsxElement {

    can with [graphData, clauses, contradictions, selectedId, highlightPair] entry {
        canvas = document.querySelector(".forge-graph-canvas");
        if canvas {
            mountForceGraph(canvas, {
                "graphData": graphData,
                "clauses": clauses,
                "contradictions": contradictions,
                "selectedId": selectedId,
                "highlightPair": highlightPair,
                "onSelect": onSelect,
            });
        }
    }

    return
        <div className="graph-box">
            <canvas className="forge-graph-canvas" />
            <motion.div
                className="graph-hint"
                initial={{"opacity": 0}}
                animate={{"opacity": 1}}
                transition={{"delay": 0.5}}
            >
                Drag nodes · Click to inspect clause
            </motion.div>
        </div>;
}
