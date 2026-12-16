# frozen_string_literal: true

module Ai
  module Lease
    class Error < StandardError; end
    class ConfigurationError < Error; end
    class BusyError < Error; end # held by another — never steal
    class ForeignHolderError < Error; end # observed holder ≠ us — never steal
    class NotHeldError < Error; end
    class InvalidStateError < Error; end

    # In-memory CAS store for CI stubs. Homelab mutate stays operator-local.
    class MemoryBackend
      Entry = Data.define(:holder_id, :heartbeat_at)

      def initialize = (@mu = Mutex.new) && (@leases = {})

      def acquire(name:, namespace:, holder_id:)
        key = "#{namespace}/#{name}"
        @mu.synchronize do
          entry = @leases[key]
          return :busy if entry && entry.holder_id != holder_id
          @leases[key] = Entry.new(holder_id:, heartbeat_at: Time.now.utc)
          entry ? :held : :acquired
        end
      end

      def heartbeat(name:, namespace:, holder_id:)
        mutate(name, namespace, holder_id) do |e|
          @leases["#{namespace}/#{name}"] = Entry.new(holder_id: e.holder_id, heartbeat_at: Time.now.utc)
          :ok
        end
      end

      def release(name:, namespace:, holder_id:)
        mutate(name, namespace, holder_id) { @leases.delete("#{namespace}/#{name}"); :released }
      end

      def holder_for(name:, namespace:) = @mu.synchronize { @leases["#{namespace}/#{name}"]&.holder_id }

      private

      def mutate(name, namespace, holder_id)
        @mu.synchronize do
          entry = @leases["#{namespace}/#{name}"]
          return :missing unless entry
          return :foreign if entry.holder_id != holder_id
          yield entry
        end
      end
    end

    # Begin → heartbeat → end for <gpu-lease-name>. Fail closed on busy/foreign.
    # Never restarts the shared LLM; never steals a foreign holder.
    class Session
      attr_reader :state, :holder_id, :lease_name, :lease_namespace

      def initialize(backend:, lease_name:, lease_namespace:, holder_id:)
        @backend, @lease_name, @lease_namespace, @holder_id = backend, lease_name, lease_namespace, holder_id
        @state = :idle
      end

      def begin!
        assert_state!(:idle)
        case @backend.acquire(name: lease_name, namespace: lease_namespace, holder_id:)
        when :acquired, :held then @state = :held
        when :busy then raise BusyError, "lease busy: #{lease_namespace}/#{lease_name}"
        else raise Error, "unexpected acquire result"
        end
        self
      end

      def heartbeat!
        assert_state!(:held)
        case @backend.heartbeat(name: lease_name, namespace: lease_namespace, holder_id:)
        when :ok then self
        when :foreign then raise ForeignHolderError, "foreign holder on heartbeat"
        when :missing then raise NotHeldError, "lease missing on heartbeat"
        else raise Error, "unexpected heartbeat result"
        end
      end

      def end!
        assert_state!(:held)
        case @backend.release(name: lease_name, namespace: lease_namespace, holder_id:)
        when :released then @state = :released
        when :missing
          # Already gone (expired/cleared elsewhere) — do not 500 after a successful turn.
          Rails.logger.warn(
            "[Ai::Lease] release no-op: lease missing #{lease_namespace}/#{lease_name} " \
            "holder=#{holder_id}"
          )
          @state = :released
        when :foreign then raise ForeignHolderError, "foreign holder on release"
        else raise Error, "unexpected release result"
        end
        self
      end

      def held? = state == :held

      private

      def assert_state!(expected)
        raise InvalidStateError, "expected #{expected}, was #{state}" unless state == expected
      end
    end
  end
end
