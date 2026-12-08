# frozen_string_literal: true

require "test_helper"

class SourcedImportsTest < ActionDispatch::IntegrationTest
  def setup
    @person = User.create!(name: "Rep")
    @account = Account.create!(name: "North")
    ApplicationController.signed_in_user = @person
    ApplicationController.signed_in_account = @account
    Ixport.register_import(:products, title: "Products", importer: "ProductImporter")
    Ixport.register_source(:github_move, title: "GitHub move")
  end

  def teardown
    ApplicationController.signed_in_user = nil
    ApplicationController.signed_in_account = nil
    Ixport.reset_registrations!
  end

  test "the imports page lists a person's sourced imports among their CSV imports, newest first" do
    Ixport::Import.create!(key: "products", person: @person, account: @account, file: { io: StringIO.new("SKU\nA1\n"), filename: "march.csv" }, created_at: 2.hours.ago)
    Ixport.open_import(:github_move, person: @person, account: @account)

    get "/data_imports"

    assert_equal [ "GitHub move", "Products" ], css_select("table [data-import-title]").map { |title| title.text.strip }
  end

  test "a sourced import's entry shows the source's title, its status and when it started, and no file name" do
    Ixport.open_import(:github_move, person: @person, account: @account).update_columns(created_at: Time.zone.local(2026, 3, 4, 9))

    get "/data_imports"

    entry = css_select("table").first
    fields = %w[import-title file-name status made-on].filter_map { |field| [ field, entry.at_css("[data-#{field}]").text.strip ] if entry.at_css("[data-#{field}]") }.to_h

    assert_equal({ "import-title" => "GitHub move", "status" => "Running", "made-on" => "Mar 4, 2026" }, fields)
  end

  test "a sourced import's entry shows the number of records recorded against it as added while it runs" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)
    2.times { |n| import.record_created(Product.create!(sku: "A#{n}", price_cents: 100)) }

    get "/data_imports"

    assert_equal "2", css_select("table [data-added]").text.strip
  end

  test "a sourced import's entry opens its result page" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)

    get "/data_imports"

    assert_equal [ "/data_imports/imports/#{import.id}" ], css_select("table tbody tr:not([hidden]) a").map { |link| link["href"] }
  end

  test "a finished sourced import's result page shows its counts and no rows-in-file count" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)
    import.update!(status: "finished", added_count: 3)

    get "/data_imports/imports/#{import.id}"

    assert_equal [ "added", "updated" ], css_select("[data-result-count]").map { |count| count["data-result-count"] }
  end

  test "a sourced import offers no mapping, preview or run" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)

    get "/data_imports/imports/#{import.id}/mapping"
    mapping = response.status
    get "/data_imports/imports/#{import.id}/preview"
    preview = response.status
    post "/data_imports/imports/#{import.id}/run"

    assert_equal [ 404, 404, 404 ], [ mapping, preview, response.status ]
  end

  test "a person whom a source's rule refuses does not see its imports listed" do
    Ixport.register_source(:github_move, title: "GitHub move", allow: ->(person, _account) { person.name == "Admin" })
    Ixport.open_import(:github_move, person: @person, account: @account)

    get "/data_imports"

    assert_empty css_select("table tbody tr")
  end

  test "a person whom a source's rule refuses is answered not found on its import's page" do
    Ixport.register_source(:github_move, title: "GitHub move", allow: ->(person, _account) { person.name == "Admin" })
    import = Ixport.open_import(:github_move, person: @person, account: @account)

    get "/data_imports/imports/#{import.id}"

    assert_response :not_found
  end

  test "an ended sourced import's page shows when it ended" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)
    travel_to(Time.zone.local(2026, 3, 4, 9, 30)) { import.finish! }

    get "/data_imports/imports/#{import.id}"

    assert_equal "Mar 4, 2026 9:30 AM", css_select("[data-ended-at]").text.strip
  end

  test "a sourced import ended as failed shows as failed with its reason" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)
    import.fail!("GitHub refused the token")

    get "/data_imports/imports/#{import.id}"

    assert_equal [ "Failed", "GitHub refused the token" ], [ css_select("[data-import-status]").text.strip, css_select("[data-import-error]").text.strip ]
  end

  test "an undone sourced import's page lists no created records" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)
    import.record_created(Product.create!(sku: "A1", price_cents: 100))
    import.undo!

    get "/data_imports/imports/#{import.id}"

    assert_select "h2", text: "Created", count: 0
  end

  test "an undone sourced import's page is titled as undone and shows its status as Undone" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)
    import.undo!

    get "/data_imports/imports/#{import.id}"

    assert_equal [ "Import undone", "Undone" ], [ css_select("h1").first.text.strip, css_select("[data-import-status]").text.strip ]
  end

  test "a stopped sourced import's page says it stopped partway and needs to be finished" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)
    import.stop!("GitHub's rate limit was reached")

    get "/data_imports/imports/#{import.id}"

    assert_equal "This import stopped partway and needs to be finished.", css_select("[data-import-stopped]").text.strip
  end

  test "a stopped sourced import's page shows why and when it stopped" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)
    travel_to(Time.zone.local(2026, 3, 4, 9, 30)) { import.stop!("GitHub's rate limit was reached") }

    get "/data_imports/imports/#{import.id}"

    assert_equal [ "GitHub's rate limit was reached", "Mar 4, 2026 9:30 AM" ], [ css_select("[data-stop-reason]").text.strip, css_select("[data-stopped-at]").text.strip ]
  end

  test "an undone sourced import's entry in the list shows its status as Undone" do
    Ixport.open_import(:github_move, person: @person, account: @account).undo!

    get "/data_imports"

    assert_equal "Undone", css_select("table [data-status]").text.strip
  end

  test "a stopped sourced import's entry in the list says it needs to be finished" do
    Ixport.open_import(:github_move, person: @person, account: @account).stop!("GitHub's rate limit was reached")

    get "/data_imports"

    assert_equal "Needs to be finished", css_select("table [data-needs-finishing]").text.strip
  end

  test "a stopped sourced import's entry in the list shows it as stopped, with why and when it stopped" do
    import = Ixport.open_import(:github_move, person: @person, account: @account)
    travel_to(Time.zone.local(2026, 3, 4, 9, 30)) { import.stop!("GitHub's rate limit was reached") }

    get "/data_imports"

    entry = css_select("table").first
    fields = %w[status stop-reason stopped-at].to_h { |field| [ field, entry.at_css("[data-#{field}]")&.text&.strip ] }

    assert_equal({ "status" => "Stopped", "stop-reason" => "GitHub's rate limit was reached", "stopped-at" => "Mar 4, 2026 9:30 AM" }, fields)
  end
end
