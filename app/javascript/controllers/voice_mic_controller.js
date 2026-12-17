import { Controller } from "@hotwired/stimulus"
import { captureSpeakError } from "glitchtip"

// Hold Speak → mic → fetch turn (keeps gesture audio unlock). Clear mic errors.
export default class extends Controller {
  static targets = ["button", "status", "pcm", "form", "wave", "label"]
  static values = { maxMs: { type: Number, default: 30000 } }

  connect() {
    this.recording = false
    this.starting = false
    this.holdActive = false
    this.chunks = []
    this.mediaRecorder = null
    this.stream = null
    this.maxTimer = null
    this.#idle()
    this.#playCoachAudio()
  }

  disconnect() { this.#teardown() }

  async holdStart(event) {
    if (event.button != null && event.button !== 0) return
    event.preventDefault()
    this.holdActive = true
    this.#unlockPlayback()
    if (this.recording || this.starting) return
    await this.#start()
    if (!this.holdActive && this.recording) this.#stop()
  }

  holdEnd(event) {
    event.preventDefault()
    this.holdActive = false
    if (this.recording) this.#stop()
  }

  holdCancel(event) {
    event.preventDefault()
    this.holdActive = false
    if (!this.recording) return
    this.chunks = []
    this.#setStatus("Recording cancelled.", "idle")
    this.#teardown()
    this.#idle()
  }

  async #start() {
    this.starting = true
    this.#setStatus("Requesting microphone…", "pending")

    if (!window.isSecureContext) {
      this.#fail("Microphone needs a secure context. Use HTTPS (e.g. https://127.0.0.1) or localhost.")
      return
    }
    if (!navigator.mediaDevices?.getUserMedia) {
      this.#fail("This browser cannot access the microphone (mediaDevices unavailable).")
      return
    }
    if (typeof MediaRecorder === "undefined") {
      this.#fail("This browser does not support MediaRecorder.")
      return
    }

    try {
      this.stream = await navigator.mediaDevices.getUserMedia({
        audio: { echoCancellation: true, noiseSuppression: true, channelCount: 1 }
      })
    } catch (error) {
      this.#fail(this.#permissionMessage(error))
      this.#teardown()
      return
    }

    if (!this.holdActive) {
      this.#stopTracks()
      this.#idle()
      this.starting = false
      return
    }

    const mime = this.#mime()
    try {
      this.chunks = []
      this.mediaRecorder = mime ? new MediaRecorder(this.stream, { mimeType: mime }) : new MediaRecorder(this.stream)
    } catch (error) {
      this.#fail(`Could not start recorder: ${error.message || error.name}`)
      this.#teardown()
      return
    }

    this.mediaRecorder.addEventListener("dataavailable", (e) => { if (e.data?.size > 0) this.chunks.push(e.data) })
    this.mediaRecorder.addEventListener("error", () => {
      this.#fail("Recording failed. Try again or check microphone permissions.")
      this.#teardown()
    })
    this.mediaRecorder.addEventListener("stop", () => this.#onStop())
    this.mediaRecorder.start(250)
    this.recording = true
    this.starting = false
    this.#ui(true)
    this.#setStatus("Listening… release to send.", "recording")
    this.#wave(true)
    this.maxTimer = window.setTimeout(() => { if (this.recording) this.#stop() }, this.maxMsValue)
  }

  #stop() {
    if (!this.mediaRecorder || this.mediaRecorder.state === "inactive") {
      this.recording = false
      this.#teardown()
      return
    }
    this.#setStatus("Processing spoken turn…", "pending")
    this.mediaRecorder.stop()
  }

  async #onStop() {
    const type = this.mediaRecorder?.mimeType || this.chunks[0]?.type || "audio/webm"
    const blob = new Blob(this.chunks, { type })
    this.recording = false
    this.#wave(false)
    this.#ui(false)
    if (this.maxTimer) { window.clearTimeout(this.maxTimer); this.maxTimer = null }
    this.#stopTracks()

    if (!blob.size) {
      this.#fail("No audio captured. Hold Speak and talk, then release.")
      return
    }
    if (!this.hasPcmTarget || !this.hasFormTarget) {
      this.#fail("Voice form is missing pcm/form targets.")
      return
    }

    try {
      const transfer = new DataTransfer()
      transfer.items.add(new File([blob], this.#filename(type), { type }))
      this.pcmTarget.files = transfer.files
    } catch (error) {
      this.#fail(`Could not attach recording: ${error.message || error.name}`)
      return
    }

    this.#setStatus("Sending spoken turn…", "pending")
    await this.#submitTurn()
  }

  async #submitTurn() {
    try {
      const res = await fetch(this.formTarget.action, {
        method: "POST", body: new FormData(this.formTarget),
        headers: { Accept: "text/html", "X-Requested-With": "XMLHttpRequest" },
        credentials: "same-origin", redirect: "follow"
      })
      const html = await res.text()
      if (!res.ok && res.status !== 503) {
        // Server renders flash.now[:alert] on 422; prefer that over the opaque fallback.
        this.#fail(this.#alertFrom(html) ||
          "Spoken turn failed. Check mic/STT/TTS/<llm-endpoint>, tip ≥ #71, then hold Speak again.")
        return
      }
      this.#applyCoachResponse(html)
      await this.#playCoachAudio()
    } catch (error) {
      this.#fail(`Could not send spoken turn: ${error.message || error}`)
    }
  }

  #alertFrom(html) {
    const doc = new DOMParser().parseFromString(html, "text/html")
    const el = doc.querySelector("#alert, .voice-workspace__flash--alert")
    return el?.textContent?.trim() || ""
  }

  #applyCoachResponse(html) {
    const doc = new DOMParser().parseFromString(html, "text/html")
    const swap = (sel) => {
      const next = doc.querySelector(sel), prev = this.element.querySelector(sel)
      if (next && prev) prev.replaceWith(next)
    }
    swap("[data-voice-transcript]"); swap("[data-voice-tts-slot]"); swap(".voice-workspace__banner")
    // Drop a prior fail flash when the next turn succeeds (or show a new one).
    const prevFlash = this.element.querySelector(".voice-workspace__flash")
    const nextFlash = doc.querySelector(".voice-workspace__flash")
    if (nextFlash && prevFlash) prevFlash.replaceWith(nextFlash)
    else if (prevFlash && !nextFlash) prevFlash.remove()
    else if (nextFlash && !prevFlash) {
      const banner = this.element.querySelector(".voice-workspace__banner")
      banner ? banner.before(nextFlash) : this.element.prepend(nextFlash)
    }
    this.element.dataset.voiceCoachState = doc.querySelector("[data-voice-coach-state='speaking']") ? "speaking" : "idle"
    this.#idle()
  }

  #unlockPlayback() {
    if (this.audioUnlocked) return
    try {
      const Ctx = window.AudioContext || window.webkitAudioContext
      if (Ctx) {
        this.audioCtx = this.audioCtx || new Ctx()
        this.audioCtx.resume?.()
        const src = this.audioCtx.createBufferSource()
        src.buffer = this.audioCtx.createBuffer(1, 1, 22050)
        src.connect(this.audioCtx.destination)
        src.start(0)
      }
      const warm = new Audio("data:audio/wav;base64,UklGRiQAAABXQVZFZm10IBAAAAABAAEAESsAACJWAAACABAAZGF0YQAAAAA=")
      warm.volume = 0.01
      warm.play().then(() => warm.pause()).catch(() => {})
      this.audioUnlocked = true
    } catch (_) { /* ignore */ }
  }

  async #playCoachAudio() {
    const el = this.element.querySelector("[data-voice-tts-audio]")
    if (!el) return
    try { el.currentTime = 0; await el.play() }
    catch (_) { this.#setStatus("Coach audio blocked. Hold Speak once to unlock playback, then try again.", "error") }
  }

  #permissionMessage(error) {
    switch (error?.name) {
      case "NotAllowedError":
      case "PermissionDeniedError":
        return "Microphone permission denied. Allow the mic for this site, then hold Speak again."
      case "NotFoundError":
      case "DevicesNotFoundError":
        return "No microphone found. Plug in a mic or check system audio settings."
      case "NotReadableError":
      case "TrackStartError":
        return "Microphone is busy or unreadable. Close other apps using the mic and retry."
      case "SecurityError":
        return "Browser blocked the mic (security). Confirm HTTPS / trusted cert for this host."
      case "OverconstrainedError":
        return "Microphone constraints could not be satisfied. Try another input device."
      default:
        return `Microphone error (${error?.name || "Error"}): ${error?.message || "unknown"}.`
    }
  }

  #mime() {
    return ["audio/webm;codecs=opus", "audio/webm", "audio/ogg;codecs=opus", "audio/mp4"]
      .find((t) => MediaRecorder.isTypeSupported?.(t)) || ""
  }

  #filename(type) {
    if (type.includes("ogg")) return "turn.ogg"
    if (type.includes("mp4") || type.includes("m4a")) return "turn.m4a"
    return "turn.webm"
  }

  #idle() {
    const speaking = this.element.dataset.voiceCoachState === "speaking"
    if (speaking) {
      this.#setStatus("F.R.I.D.A.Y. speaking\nPlaying feedback…", "speaking")
      this.#wave(true)
    } else {
      this.#setStatus("Hold Speak to talk", "idle")
      this.#wave(false)
    }
    this.#ui(false)
  }

  #fail(text) {
    this.starting = false
    this.#setStatus(text, "error")
    this.#ui(false)
    captureSpeakError(text)
  }

  #setStatus(text, kind = "idle") {
    if (!this.hasStatusTarget) return
    this.statusTarget.textContent = text
    this.statusTarget.dataset.voiceMicStatus = kind
    this.statusTarget.setAttribute("role", kind === "error" ? "alert" : "status")
  }

  #ui(recording) {
    if (this.hasButtonTarget) {
      this.buttonTarget.setAttribute("aria-pressed", recording ? "true" : "false")
      this.buttonTarget.dataset.recording = recording ? "true" : "false"
    }
    if (this.hasLabelTarget) this.labelTarget.textContent = recording ? "Release" : "Speak"
  }

  #wave(active) {
    if (!this.hasWaveTarget) return
    this.waveTarget.dataset.active = active ? "true" : "false"
    this.waveTarget.setAttribute("aria-hidden", active ? "false" : "true")
  }

  #stopTracks() {
    this.stream?.getTracks()?.forEach((t) => t.stop())
    this.stream = null
    this.mediaRecorder = null
    this.chunks = []
  }

  #teardown() {
    if (this.maxTimer) { window.clearTimeout(this.maxTimer); this.maxTimer = null }
    if (this.mediaRecorder && this.mediaRecorder.state !== "inactive") {
      try { this.mediaRecorder.stop() } catch (_) { /* ignore */ }
    }
    this.recording = false
    this.starting = false
    this.#stopTracks()
  }
}
