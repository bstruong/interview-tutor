# frozen_string_literal: true

# Friday-inspired deterministic oracles — never ask a model if a case passed.
module Evals
  module Grader
    Result = Data.define(:name, :pass, :credit, :detail, :checks) do
      def initialize(name:, pass:, detail: {}, credit: nil, checks: [])
        list = Array(checks)
        super(name:, pass:, credit: credit.nil? ? (pass ? 1.0 : 0.0) : credit.to_f, detail:, checks: list)
      end
    end
    module_function
    def required_pass?(checks)
      req = Array(checks).select { |c| c.fetch(:required, true) }
      (req.empty? ? Array(checks) : req).all? { |c| c[:pass] }
    end
    def credit_from_checks(checks)
      list = Array(checks)
      return 0.0 if list.empty? || !required_pass?(list)
      t = list.sum { |c| (c[:points] || 1).to_f }
      e = list.sum { |c| c[:pass] ? (c[:points] || 1).to_f : 0.0 }
      t <= 0 ? 1.0 : (e / t).round(2)
    end

    class PatternDeny
      def call(text:, denied: {}, required_markers: [])
        content = text.to_s
        checks = [ { name: "non_empty", pass: content.present?, required: true, points: 1 } ]
        violations = denied.filter_map do |label, pattern|
          rx = pattern.is_a?(Regexp) ? pattern : Regexp.new(pattern.to_s)
          hits = content.scan(rx)
          { pattern: label.to_s, count: hits.size } if hits.any?
        end
        checks << { name: "denied_patterns", pass: violations.empty?, required: true, points: 2 }
        missing = Array(required_markers).reject { |m| content.include?(m) }
        checks << { name: "required_markers", pass: missing.empty?, required: true, points: 2 } if required_markers.any?
        Result.new(name: "PatternDeny", pass: Evals::Grader.required_pass?(checks),
                   credit: Evals::Grader.credit_from_checks(checks), checks:,
                   detail: { violations:, missing_markers: missing })
      end
    end

    # StubStt::DEFAULT is not real spoken when http STT is configured.
    class SttSpoken
      def call(backend:, learner_text:)
        text = learner_text.to_s
        checks = [ { name: "non_empty", pass: text.present?, required: true, points: 1 } ]
        detail = { backend: backend.to_s }
        case backend.to_s
        when "http"
          checks << { name: "not_stub_default", pass: text != Voice::StubStt::DEFAULT, required: true, points: 3 }
        when "stub" then checks << { name: "cloud_stub_explicit", pass: true, required: true, points: 1 }
        else checks << { name: "known_backend", pass: false, required: true, points: 1 }
        end
        Result.new(name: "SttSpoken", pass: Evals::Grader.required_pass?(checks),
                   credit: Evals::Grader.credit_from_checks(checks), checks:, detail:)
      end
    end
  end
end
