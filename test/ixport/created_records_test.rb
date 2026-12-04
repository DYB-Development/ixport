# frozen_string_literal: true

require "test_helper"

class Ixport::CreatedRecordsTest < ActiveSupport::TestCase
  def setup
    @person = User.create!(name: "Rep")
    @account = Account.create!(name: "North")
    Ixport.register_source(:github_move, title: "GitHub move")
    @import = Ixport.open_import(:github_move, person: @person, account: @account)
  end

  def teardown
    Ixport.reset_registrations!
  end

  test "a host records a record it created against an open import" do
    product = Product.create!(sku: "A1", price_cents: 100)

    @import.record_created(product)

    assert_equal [ product ], @import.created_records.map(&:record)
  end

  test "recording the same record against an import twice keeps it once" do
    product = Product.create!(sku: "A1", price_cents: 100)

    2.times { @import.record_created(product) }

    assert_equal 1, @import.created_records.count
  end

  test "recording a record against an ended import raises an error" do
    @import.finish!

    assert_raises(Ixport::ImportEnded) { @import.record_created(Product.create!(sku: "A1", price_cents: 100)) }
  end

  test "a sourced import opened over an hour ago with a record recorded since is not stalled" do
    @import.update_columns(created_at: 2.hours.ago, updated_at: 2.hours.ago)

    @import.record_created(Product.create!(sku: "A1", price_cents: 100))

    assert_not @import.reload.stalled?
  end

  test "a sourced import with nothing recorded against it for an hour is stalled" do
    travel_to(2.hours.ago) { @import.record_created(Product.create!(sku: "A1", price_cents: 100)) }

    assert @import.reload.stalled?
  end

  test "a stopped import takes more records and can then be ended as finished" do
    @import.stop!("GitHub's rate limit was reached")

    @import.record_created(Product.create!(sku: "A1", price_cents: 100))
    @import.finish!

    assert_equal [ 1, "finished" ], [ @import.created_records.count, @import.reload.status ]
  end

  test "recording a record against a stopped import shows it as running again" do
    @import.stop!("GitHub's rate limit was reached")

    @import.record_created(Product.create!(sku: "A1", price_cents: 100))

    assert @import.reload.running?
  end
end
