# frozen_string_literal: true

require "test_helper"

class Ai::Lease::SessionTest < ActiveSupport::TestCase
  NAME = "<gpu-lease-name>"
  NS = "<gpu-lease-namespace>"

  setup do
    @b = Ai::Lease::MemoryBackend.new
    @s = Ai::Lease::Session.new(backend: @b, lease_name: NAME, lease_namespace: NS, holder_id: "tutor-a")
  end

  test "begin heartbeat end happy path" do
    @s.begin!
    assert @s.held?
    assert_equal "tutor-a", @b.holder_for(name: NAME, namespace: NS)
    @s.heartbeat!
    @s.end!
    assert_equal :released, @s.state
    assert_nil @b.holder_for(name: NAME, namespace: NS)
  end

  test "begin fails closed when busy" do
    Ai::Lease::Session.new(backend: @b, lease_name: NAME, lease_namespace: NS, holder_id: "other").begin!
    assert_raises(Ai::Lease::BusyError) { @s.begin! }
    assert_equal :idle, @s.state
    assert_equal "other", @b.holder_for(name: NAME, namespace: NS)
  end

  test "heartbeat and end fail closed on foreign" do
    foreign = Class.new {
      def acquire(**) = :acquired
      def heartbeat(**) = :foreign
      def release(**) = :foreign
    }.new
    s = Ai::Lease::Session.new(backend: foreign, lease_name: NAME, lease_namespace: NS, holder_id: "tutor-a")
    s.begin!
    assert_raises(Ai::Lease::ForeignHolderError) { s.heartbeat! }
    assert_raises(Ai::Lease::ForeignHolderError) { s.end! }
    assert s.held?
  end
end
