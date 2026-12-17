# frozen_string_literal: true

# GlitchTip-compatible (Sentry protocol). No-op when SENTRY_DSN is unset.
return if ENV["SENTRY_DSN"].to_s.strip.empty?

Sentry.init do |config|
  config.dsn = ENV["SENTRY_DSN"]
  config.environment = ENV.fetch("SENTRY_ENVIRONMENT", Rails.env)
  config.release = ENV["SENTRY_RELEASE"].presence
  config.send_default_pii = false
  config.breadcrumbs_logger = [ :active_support_logger ]
  config.traces_sample_rate = 0.0
  config.before_send = ->(event, _hint) { Observability::Glitchtip.scrub_event(event) }
end
