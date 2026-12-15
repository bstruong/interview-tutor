# frozen_string_literal: true

module Ai
  # UX payload when lease begin fails closed. Never steals; never opens Hybrid.
  class BusyLeaseSignal
    Payload = Data.define(:kind, :message, :wait)

    BUSY = Payload.new(
      kind: :busy_lease,
      message: "Coach GPU lease is busy. Wait and retry — the tutor never steals.",
      wait: true
    )
    FOREIGN = Payload.new(
      kind: :foreign_holder,
      message: "Coach GPU lease is held by another session. Wait — never steal.",
      wait: true
    )

    def self.from_error(error)
      case error
      when Lease::BusyError then BUSY
      when Lease::ForeignHolderError then FOREIGN
      else
        raise ArgumentError, "not a fail-closed lease error: #{error.class}"
      end
    end

    # Begin lease or return busy/foreign signal. Does not steal.
    def self.begin_or_signal(session)
      session.begin!
      [ :ok, session ]
    rescue Lease::BusyError, Lease::ForeignHolderError => e
      [ :busy, from_error(e) ]
    end
  end
end
