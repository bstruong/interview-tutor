# frozen_string_literal: true

require "test_helper"

class Ai::BusyLeaseSignalTest < ActiveSupport::TestCase
  NAME = "<gpu-lease-name>"
  NS = "<gpu-lease-namespace>"

  setup do
    @backend = Ai::Lease::MemoryBackend.new
    @session = Ai::Lease::Session.new(
      backend: @backend, lease_name: NAME, lease_namespace: NS, holder_id: "tutor-a"
    )
  end

  test "begin_or_signal returns ok when free" do
    status, value = Ai::BusyLeaseSignal.begin_or_signal(@session)
    assert_equal :ok, status
    assert value.held?
  end

  test "begin_or_signal returns busy signal and never steals" do
    Ai::Lease::Session.new(
      backend: @backend, lease_name: NAME, lease_namespace: NS, holder_id: "other"
    ).begin!
    status, signal = Ai::BusyLeaseSignal.begin_or_signal(@session)
    assert_equal :busy, status
    assert_equal :busy_lease, signal.kind
    assert signal.wait
    assert_equal :idle, @session.state
    assert_equal "other", @backend.holder_for(name: NAME, namespace: NS)
  end

  test "from_error maps foreign holder" do
    signal = Ai::BusyLeaseSignal.from_error(Ai::Lease::ForeignHolderError.new("x"))
    assert_equal :foreign_holder, signal.kind
    assert signal.wait
  end
end
