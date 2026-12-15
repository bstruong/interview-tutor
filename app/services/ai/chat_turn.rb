# frozen_string_literal: true

module Ai
  # Stub tutor chat turn: begin → stream → end (graded coach later).
  class ChatTurn
    attr_reader :assistant_text, :events

    def initialize(lease_session:, chat_client:)
      @lease_session, @chat_client = lease_session, chat_client
      @assistant_text, @events = "", []
    end

    def run!(messages:)
      @lease_session.begin!
      @events << :began
      @lease_session.heartbeat!
      @events << :heartbeat
      @assistant_text = @chat_client.stream_chat(messages:)
      @events << :streamed
      @lease_session.end!
      @events << :ended
      @assistant_text
    ensure
      release_if_held!
    end

    private

    def release_if_held!
      return unless @lease_session.held?
      @lease_session.end!
      @events << :ended_ensure
    rescue Lease::Error
      @events << :end_failed
    end
  end
end
