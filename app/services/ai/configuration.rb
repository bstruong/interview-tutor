# frozen_string_literal: true

module Ai
  # Env-backed LLM + GPU lease settings. Placeholders only in git.
  class Configuration
    class HostedLlmError < Lease::ConfigurationError; end

    ATTRS = %i[llm_base_url llm_model llm_max_tokens gpu_lease_name gpu_lease_namespace holder_id ai_mode].freeze
    attr_reader(*ATTRS)

    # Bet D: fail closed on hosted token spend. Placeholders / local endpoints only.
    HOSTED_LLM = %r{
      api\.openai\.com|api\.anthropic\.com|generativelanguage\.googleapis\.com|
      api\.cohere\.ai|api\.groq\.com|api\.mistral\.ai|openrouter\.ai
    }ix

    def self.from_env(env = ENV)
      new(
        llm_base_url: env["LLM_BASE_URL"].presence,
        llm_model: env["LLM_MODEL"].presence || "<coach-preset-id>",
        llm_max_tokens: (env["LLM_MAX_TOKENS"].presence || ChatClient::DEFAULT_MAX_TOKENS).to_i,
        gpu_lease_name: env["GPU_LEASE_NAME"].presence,
        gpu_lease_namespace: env["GPU_LEASE_NAMESPACE"].presence,
        holder_id: env["GPU_LEASE_HOLDER_ID"].presence,
        ai_mode: env["AI_MODE"].presence || "local_only"
      )
    end

    def initialize(**attrs) = ATTRS.each { |k| instance_variable_set(:"@#{k}", attrs[k]) }

    def require_lease!
      missing = { gpu_lease_name:, gpu_lease_namespace:, holder_id: }.compact_blank.keys
      raise Lease::ConfigurationError, "missing #{missing.join(', ')}" if missing.any?
      self
    end

    def require_llm!
      raise Lease::ConfigurationError, "missing llm_base_url" if llm_base_url.blank?
      self
    end

    def reject_hosted!
      if ai_mode.to_s != "local_only"
        raise HostedLlmError, "AI_MODE must be local_only for Bet D (was #{ai_mode.inspect})"
      end
      if llm_base_url.present? && HOSTED_LLM.match?(llm_base_url)
        raise HostedLlmError, "hosted LLM endpoint refused — use local <llm-endpoint> only"
      end
      self
    end
  end
end

