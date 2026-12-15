# frozen_string_literal: true

module Typing
  # Bet B lease + local LLM for typing coach. Fail closed if hosted.
  class LocalStack
    class << self
      attr_accessor :test_double
      def shared_lease_backend = (@shared_lease_backend ||= Ai::Lease::MemoryBackend.new)

      def build(env: ENV, transport: Ai::SseHttpTransport.new, lease_backend: nil)
        return test_double if test_double
        config = Ai::Configuration.from_env(env).require_lease!.require_llm!.reject_hosted!
        lease = Ai::Lease::Session.new(
          backend: lease_backend || shared_lease_backend, lease_name: config.gpu_lease_name,
          lease_namespace: config.gpu_lease_namespace, holder_id: config.holder_id
        )
        new(config:, lease_session: lease, chat_client: Ai::ChatClient.from_configuration(config, transport:))
      end
    end

    attr_reader :config, :lease_session, :chat_client
    def initialize(config:, lease_session:, chat_client:) = (@config, @lease_session, @chat_client = config, lease_session, chat_client)
  end
end
