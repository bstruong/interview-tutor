# frozen_string_literal: true

module Ai
  # Optional GenAI spans for on-machine Phoenix. Off unless OTEL_GENAI_TRACING=1.
  # Scrubs PII; never records PCM/audio. Cloud keeps flag off (no Homelab UI).
  class GenaiTracer
    MAX_CHARS = 2_000
    Span = Data.define(:name, :attributes, :status, :duration_ms)

    class NullSink
      def export(_span) = nil
    end

    class MemorySink
      attr_reader :spans
      def initialize = @spans = []
      def export(span) = @spans << span
    end

    class << self
      attr_writer :sink
      def enabled?(env = ENV) = env["OTEL_GENAI_TRACING"].to_s == "1"
      def sink = @sink ||= NullSink.new
      def reset! = @sink = nil
      def trace(model:, messages:) = enabled? ? new(model:, messages:).trace { yield } : yield
    end

    def initialize(model:, messages:, sink: self.class.sink)
      @model, @messages, @sink = model, messages, sink
    end

    def trace
      t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      out = yield
      finish(:ok, scrub(out), t0)
      out
    rescue StandardError => e
      finish(:error, scrub(e.class.name), t0)
      raise
    end

    private

    def finish(status, output, t0)
      ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - t0) * 1000).round(2)
      attrs = {
        "gen_ai.operation.name" => "chat",
        "gen_ai.request.model" => @model.to_s,
        "gen_ai.input.messages" => scrubbed_messages,
        "gen_ai.output" => (status == :ok ? output : nil),
        "error.type" => (status == :error ? output : nil)
      }.compact
      @sink.export(Span.new(name: "gen_ai.chat", attributes: attrs, status:, duration_ms: ms))
    end

    def scrubbed_messages
      Array(@messages).map { |m| { "role" => m[:role] || m["role"], "content" => scrub(m[:content] || m["content"]) } }
    end

    def scrub(text) = Voice::PiiScrub.call(text.to_s).text.byteslice(0, MAX_CHARS)
  end
end
