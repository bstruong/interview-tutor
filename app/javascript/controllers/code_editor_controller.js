import { Controller } from "@hotwired/stimulus"

// CodeMirror 6 via esm.sh (self-host pin later). Exposes live buffer + optional
// selection/cursor for every typing coach turn. Ruby highlighting uses
// legacy-modes + classHighlighter; token colors live in voice_workspace.css
// (Propshaft plain CSS — no Tailwind JIT).
//
// Match codemirror@6.0.1's esm.sh import URLs (?target=es2022 + ^ ranges) so
// the browser shares one @codemirror/state graph. A second state copy makes
// StreamLanguage facets no-ops → plain black text, no .tok-* spans.
const CM_BUNDLE = "https://esm.sh/codemirror@6.0.1"
const CM_STATE = "https://esm.sh/@codemirror/state@^6.0.0?target=es2022"
const CM_LANG = "https://esm.sh/@codemirror/language@^6.0.0?target=es2022"
const CM_RUBY = "https://esm.sh/@codemirror/legacy-modes@6.4.2/mode/ruby"
const CM_HL = "https://esm.sh/@lezer/highlight@^1.0.0?target=es2022"

export default class extends Controller {
  static targets = ["host", "buffer", "selection", "cursor", "status"]
  static values = { doc: String }

  async connect() {
    this.#setStatus("Loading editor…")
    try {
      const [
        { EditorView, basicSetup },
        { EditorState },
        { StreamLanguage, syntaxHighlighting },
        { ruby },
        { classHighlighter }
      ] = await Promise.all([
        import(/* @vite-ignore */ CM_BUNDLE),
        import(/* @vite-ignore */ CM_STATE),
        import(/* @vite-ignore */ CM_LANG),
        import(/* @vite-ignore */ CM_RUBY),
        import(/* @vite-ignore */ CM_HL)
      ])

      const sync = EditorView.updateListener.of((update) => {
        if (update.docChanged || update.selectionSet) this.#syncFields(update.state)
      })

      this.view = new EditorView({
        parent: this.hostTarget,
        state: EditorState.create({
          doc: this.docValue || "",
          extensions: [
            basicSetup,
            StreamLanguage.define(ruby),
            syntaxHighlighting(classHighlighter),
            sync,
            EditorView.lineWrapping
          ]
        })
      })

      this.#syncFields(this.view.state)
      this.#setStatus("Editor ready — coach turns include this live buffer.")
    } catch (error) {
      console.error("CodeMirror load failed", error)
      this.#setStatus("Editor failed to load. Check Homelab network / esm.sh.")
    }
  }

  disconnect() {
    this.view?.destroy()
    this.view = null
  }

  // Public: snapshot for coach turn payload (Stimulus actions / forms).
  snapshot() {
    if (!this.view) {
      return {
        buffer: this.hasBufferTarget ? this.bufferTarget.value : "",
        selection: this.hasSelectionTarget ? this.selectionTarget.value : "",
        cursor: this.hasCursorTarget ? this.cursorTarget.value : ""
      }
    }
    this.#syncFields(this.view.state)
    return {
      buffer: this.bufferTarget.value,
      selection: this.selectionTarget.value,
      cursor: this.cursorTarget.value
    }
  }

  #syncFields(state) {
    const buffer = state.doc.toString()
    const main = state.selection.main
    const selected = main.empty ? "" : state.doc.sliceString(main.from, main.to)

    if (this.hasBufferTarget) this.bufferTarget.value = buffer
    if (this.hasSelectionTarget) this.selectionTarget.value = selected
    if (this.hasCursorTarget) this.cursorTarget.value = String(main.head)
  }

  #setStatus(text) {
    if (this.hasStatusTarget) this.statusTarget.textContent = text
  }
}
