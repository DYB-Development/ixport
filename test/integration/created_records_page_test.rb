# frozen_string_literal: true

require "test_helper"

class CreatedRecordsPageTest < ActionDispatch::IntegrationTest
  def setup
    @person = User.create!(name: "Rep")
    @account = Account.create!(name: "North")
    ApplicationController.signed_in_user = @person
    ApplicationController.signed_in_account = @account
    Ixport.register_source(:github_move, title: "GitHub move")
    @import = Ixport.open_import(:github_move, person: @person, account: @account)
  end

  def teardown
    ApplicationController.signed_in_user = nil
    ApplicationController.signed_in_account = nil
    Ixport.reset_registrations!
  end

  test "an import's result page shows a summary table with one row per record type and how many of that type it created" do
    Ixport.register_kind(Product, label: "Item", name: ->(product) { "SKU #{product.sku}" }, path: ->(product) { "/products/#{product.id}" })
    2.times { |n| @import.record_created(Product.create!(sku: "A#{n}", price_cents: 100)) }
    @import.record_created(Account.create!(name: "South"))

    get "/data_imports/imports/#{@import.id}"

    assert_equal [ [ "Account", "1" ], [ "Item", "2" ] ], table_rows
  end

  test "each record type in the result page's summary links to the page of the import's records of that type" do
    @import.record_created(Product.create!(sku: "A1", price_cents: 100))

    get "/data_imports/imports/#{@import.id}"

    assert_equal [ "/data_imports/imports/#{@import.id}/records/Product" ], css_select("table tbody tr a").map { |link| link["href"] }
  end

  test "a record type's page lists the import's records of that type as a table, each by its registered name linked to the host's page" do
    Ixport.register_kind(Product, label: "Item", name: ->(product) { "SKU #{product.sku}" }, path: ->(product) { "/products/#{product.id}" })
    product = Product.create!(sku: "A1", price_cents: 100)
    @import.record_created(product)
    @import.record_created(Account.create!(name: "South"))

    get "/data_imports/imports/#{@import.id}/records/Product"

    assert_equal [ [ "SKU A1", "/products/#{product.id}" ] ], css_select("table tbody tr").map { |row| [ row.text.strip, row.at_css("a")&.[]("href") ] }
  end

  test "an import's result page lists the records recorded against it grouped by kind with a count for each kind" do
    2.times { |n| @import.record_created(Product.create!(sku: "A#{n}", price_cents: 100)) }
    @import.record_created(Account.create!(name: "South"))

    get "/data_imports/imports/#{@import.id}"

    groups = css_select("[data-created-kind]").map { |group| [ group["data-created-kind"], group.at_css("[data-created-count]").text.strip, group.css("[data-created-record]").size ] }
    assert_equal [ [ "Account", "1", 1 ], [ "Product", "2", 2 ] ], groups
  end

  test "each listed record shows its kind's label and the name the host registered, linked to the page the host gave" do
    Ixport.register_kind(Product, label: "Item", name: ->(product) { "SKU #{product.sku}" }, path: ->(product) { "/products/#{product.id}" })
    product = Product.create!(sku: "A1", price_cents: 100)
    @import.record_created(product)

    get "/data_imports/imports/#{@import.id}"

    group = css_select("[data-created-kind]").first
    link = group.at_css("[data-created-record] a")
    assert_equal [ "Item", "SKU A1", "/products/#{product.id}" ], [ group.at_css("[data-created-label]").text.strip, link.text.strip, link["href"] ]
  end

  test "a record of a class the host registered nothing for is listed by its class name and id, unlinked" do
    account = Account.create!(name: "South")
    @import.record_created(account)

    get "/data_imports/imports/#{@import.id}"

    record = css_select("[data-created-record]").first
    assert_equal [ "Account #{account.id}", nil ], [ record.text.strip, record.at_css("a") ]
  end

  test "a record deleted since it was recorded is listed as deleted and the page still opens" do
    Ixport.register_kind(Product, label: "Item", name: ->(product) { "SKU #{product.sku}" }, path: ->(product) { "/products/#{product.id}" })
    product = Product.create!(sku: "A1", price_cents: 100)
    @import.record_created(product)
    product.destroy!

    get "/data_imports/imports/#{@import.id}"

    record = css_select("[data-created-record]").first
    assert_equal [ 200, "Product #{product.id} (deleted)", nil ], [ response.status, record.text.strip, record.at_css("a") ]
  end

  private

  def table_rows
    css_select("table tbody tr").map { |row| row.css("td").map { |cell| cell.text.strip } }
  end
end
