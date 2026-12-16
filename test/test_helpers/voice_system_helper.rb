# frozen_string_literal: true

module VoiceSystemHelper
  FixtureTransport = Class.new do
    def initialize(sse) = @sse = sse
    attr_reader :last_body
    def post_sse(_u, body)
      @last_body = body
      @sse.each_line { |l| (l = l.strip).start_with?("data:") && yield(l.delete_prefix("data:").strip) }
    end
  end

  def install_local_voice_stack!
    # Cloud/CI must opt into stub STT/TTS explicitly (no silent product default).
    ENV["VOICE_STT_BACKEND"] = "stub"
    ENV["VOICE_TTS_BACKEND"] = "stub"
    @voice_lease_backend = Ai::Lease::MemoryBackend.new
    @voice_transport = FixtureTransport.new(file_fixture("ai/chat_completion.sse").read)
    cfg = Ai::Configuration.new(
      llm_base_url: "http://<llm-endpoint>:8080/v1", llm_model: "<coach-preset-id>", llm_max_tokens: 512,
      gpu_lease_name: "<gpu-lease-name>", gpu_lease_namespace: "<gpu-lease-namespace>",
      holder_id: "tutor-a", ai_mode: "local_only"
    )
    lease = Ai::Lease::Session.new(backend: @voice_lease_backend, lease_name: cfg.gpu_lease_name,
                                   lease_namespace: cfg.gpu_lease_namespace, holder_id: cfg.holder_id)
    Typing::LocalStack.test_double = Typing::LocalStack.new(
      config: cfg, lease_session: lease,
      chat_client: Ai::ChatClient.new(base_url: cfg.llm_base_url, model: cfg.llm_model,
                                      transport: @voice_transport, max_tokens: 512)
    )
  end

  def clear_local_voice_stack!
    Typing::LocalStack.test_double = nil
    ENV.delete("VOICE_STT_BACKEND")
    ENV.delete("VOICE_TTS_BACKEND")
  end

  def hold_foreign_gpu_lease!
    Ai::Lease::Session.new(backend: @voice_lease_backend, lease_name: "<gpu-lease-name>",
                           lease_namespace: "<gpu-lease-namespace>", holder_id: "other").begin!
  end

  # Cookie sign-in — login form uses Tailwind `contents`, which headless Chrome often won't submit.
  def sign_in_via_browser!(user: users(:one))
    visit root_path
    sess = user.sessions.create!(user_agent: "system-test", ip_address: "127.0.0.1")
    jar = ActionDispatch::Request.new(Rails.application.env_config).cookie_jar
    jar.signed.permanent[:session_id] = { value: sess.id, httponly: true, same_site: :lax }
    cookie = jar.instance_variable_get(:@set_cookies).fetch("session_id")
    page.driver.browser.manage.add_cookie(name: "session_id", value: cookie[:value],
                                          path: cookie[:path] || "/", secure: false, httpOnly: true, sameSite: "Lax")
    visit root_path
    assert_no_current_path new_session_path, wait: 5
  end

  def wait_for_codemirror!
    assert_selector "[data-controller~='code-editor'] .cm-editor", wait: 20
    assert_text "Editor ready", wait: 20
    assert_selector "[data-voice-editor='buffer']", visible: :all
  end

  def set_live_editor_buffer!(source)
    page.execute_script("const i=document.querySelector('[data-voice-editor=buffer]'); i.value=arguments[0]; i.setAttribute('value', arguments[0]);", source)
  end

  # Stub getUserMedia + MediaRecorder — no real hardware in CI.
  def stub_browser_mic!
    page.execute_script(<<~JS)
      (() => {
        const bytes = Uint8Array.from(atob("UklGRiQAAABXQVZFZm10IBAAAAABAAEAESsAACJWAAACABAAZGF0YQAAAAA="), c => c.charCodeAt(0));
        class StubMR {
          constructor(s, o = {}) { this.mimeType = o.mimeType || "audio/webm"; this.state = "inactive"; this._l = {}; }
          static isTypeSupported() { return true; }
          addEventListener(t, f) { (this._l[t] ||= []).push(f); }
          start() { this.state = "recording"; this._t = setTimeout(() => this._e("dataavailable", { data: new Blob([bytes], { type: this.mimeType }) }), 30); }
          stop() { this.state = "inactive"; clearTimeout(this._t); this._e("dataavailable", { data: new Blob([bytes], { type: this.mimeType }) }); this._e("stop", {}); }
          _e(t, ev) { (this._l[t] || []).forEach(f => f(ev)); }
        }
        const track = { kind: "audio", stop() {}, addEventListener() {}, removeEventListener() {} };
        const stream = { getTracks() { return [track]; }, getAudioTracks() { return [track]; } };
        navigator.mediaDevices = navigator.mediaDevices || {};
        navigator.mediaDevices.getUserMedia = async () => stream;
        window.MediaRecorder = StubMR;
      })();
    JS
  end

  # Hold-to-talk matching voice-mic pointerdown / pointerup.
  def speak_turn!
    btn = find("[data-voice-mic='start']")
    page.execute_script('arguments[0].dispatchEvent(new PointerEvent("pointerdown",{bubbles:true,cancelable:true,button:0,pointerId:1,pointerType:"mouse"}))', btn.native)
    assert_selector "[data-voice-mic-status='recording'], [data-recording='true']", wait: 10
    sleep 0.35
    page.execute_script('arguments[0].dispatchEvent(new PointerEvent("pointerup",{bubbles:true,cancelable:true,button:0,pointerId:1,pointerType:"mouse"}))', btn.native)
  end
end
