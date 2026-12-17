// Speak/mic → GlitchTip store API. No-op without meta[name=sentry-dsn].
const scrub = (t) => String(t || "")
  .replace(/[^\s"']+\.(?:webm|wav|ogg|oga|m4a|mp3|pcm|flac)\b/gi, "[filtered]")
  .replace(/\b(?:pcm|audio|learner_text|coach_text|transcript|password|token)\b/gi, "[filtered]")

export function captureSpeakError(message, error) {
  const dsn = document.querySelector('meta[name="sentry-dsn"]')?.content?.trim()
  if (!dsn) return
  let parsed
  try {
    const u = new URL(dsn)
    const id = u.pathname.replace(/^\/+/, "").split("/")[0]
    parsed = id && u.username ? { url: `${u.protocol}//${u.host}/api/${id}/store/`, key: u.username } : null
  } catch (_) { return }
  if (!parsed) return
  fetch(parsed.url, {
    method: "POST", keepalive: true, mode: "cors", credentials: "omit",
    headers: {
      "Content-Type": "application/json",
      "X-Sentry-Auth": `Sentry sentry_version=7, sentry_client=interview-tutor-js/1.0, sentry_key=${parsed.key}`
    },
    body: JSON.stringify({
      event_id: crypto.randomUUID?.()?.replace(/-/g, "") || `${Date.now()}`,
      timestamp: new Date().toISOString(), platform: "javascript", level: "error", logger: "voice_mic",
      message: scrub(message || error?.message || "Speak/mic error"), tags: { surface: "speak_mic" },
      exception: error ? { values: [{ type: scrub(error.name || "Error"), value: scrub(error.message || String(error)) }] } : undefined
    })
  }).catch(() => {})
}
