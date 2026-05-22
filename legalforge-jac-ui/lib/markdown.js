// Minimal markdown -> HTML converter used by the Report tab.
// Mirrors the regex pipeline from frontend-ui/src/components/showcase/FindingRail.jsx
//   ### Heading  -> <h3>Heading</h3>
//   **bold**     -> <strong>bold</strong>
//   \n           -> <br/>

export function reportToHtml(src) {
  if (!src || typeof src !== "string") return "No report generated.";
  return src
    .replace(/### (.*)/g, "<h3>$1</h3>")
    .replace(/\*\*(.*?)\*\*/g, "<strong>$1</strong>")
    .replace(/\n/g, "<br/>");
}
