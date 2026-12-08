# frozen_string_literal: true

require "test_helper"

class Ixport::SourcedImportTest < ActiveSupport::TestCase
  def setup
    @person = User.create!(name: "Rep")
    @account = Account.create!(name: "North")
    Ixport.register_source(:github_move, title: "GitHub move")
  end

  def teardown
    Ixport.reset_registrations!
  end

  test "a host opens an import from a registered source for a person and an account with no file" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)

    assert_equal [ true, "github_move", @person, @account ], [ import.persisted?, import.source, import.person, import.account ]
  end

  test "an import opened from a source is running from the moment it opens" do
    assert Ixport.open_import(:github_move, person: @person, account: @account).running?
  end

  test "opening an import from a source that is not registered raises an error naming the source" do
    error = assert_raises(Ixport::UnknownSource) { Ixport.open_import(:census, person: @person, account: @account) }

    assert_includes error.message, "census"
  end

  test "a host ends a sourced import as finished" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)

    import.finish!

    assert import.reload.finished?
  end

  test "a host ends a sourced import as failed with a reason" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)

    import.fail!("GitHub refused the token")

    assert_equal [ "failed", "GitHub refused the token" ], [ import.reload.status, import.error_message ]
  end

  test "ending an import that has already ended raises an error" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)
    import.finish!

    assert_raises(Ixport::ImportEnded) { import.fail!("GitHub refused the token") }
  end

  test "a host marks a sourced import as stopped partway with a reason" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)

    import.stop!("GitHub's rate limit was reached")

    assert_equal [ "stopped", "GitHub's rate limit was reached" ], [ import.reload.status, import.stop_reason ]
  end

  test "stopping an import that has already ended raises an error" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)
    import.finish!

    assert_raises(Ixport::ImportEnded) { import.stop!("GitHub's rate limit was reached") }
  end

  test "a host marks a sourced import as undone" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)

    import.undo!

    assert import.reload.undone?
  end

  test "recording a created record against an undone import raises an error" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)
    import.undo!

    assert_raises(Ixport::ImportEnded) { import.record_created(Product.create!(sku: "A1", price_cents: 100)) }
  end

  test "finishing, failing or stopping an undone import raises an error" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)
    import.undo!

    raised = [ -> { import.finish! }, -> { import.fail!("late") }, -> { import.stop!("late") } ].map { |ending| assert_raises(Ixport::ImportEnded) { ending.call }.class }

    assert_equal [ Ixport::ImportEnded ] * 3, raised
  end

  test "a stopped import is not stalled however long it waits" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)
    travel_to(30.days.ago) { import.stop!("GitHub's rate limit was reached") }

    assert_not import.reload.stalled?
  end
end
