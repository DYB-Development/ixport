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

    assert_equal [ "GitHub move", "Products" ], css_select("[data-past-import] [data-import-title]").map { |title| title.text.strip }
  end
end
