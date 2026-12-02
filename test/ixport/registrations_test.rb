# frozen_string_literal: true

require "test_helper"

class Ixport::RegistrationsTest < ActiveSupport::TestCase
  class ProductImportPolicy
    def initialize(person, account)
      @person = person
      @account = account
    end

    def create?
      @person == "admin"
    end
  end

  def teardown
    Ixport.reset_registrations!
  end

  test "a host registers a mapped import by its key, its title and the name of its importer class" do
    Ixport.register_import(:products, title: "Products", importer: "ProductImporter")

    assert_equal [ "Products", "ProductImporter" ], [ Ixport.registration(:products).title, Ixport.registration(:products).importer ]
  end

  test "a host registers an import that refuses the whole file when any row is refused" do
    Ixport.register_import(:questions, title: "Questions", importer: "QuestionImporter", refuse_whole_file: true)

    assert Ixport.registration(:questions).refuse_whole_file
  end

  test "a registered import whose importer class does not exist raises an error naming the class" do
    Ixport.register_import(:products, title: "Products", importer: "MissingProductImporter")

    error = assert_raises(Ixport::MissingImporter) { Ixport.check_registrations! }

    assert_includes error.message, "MissingProductImporter"
  end

  test "a host registers a fixed export by its key, its title and the name of its exporter class" do
    Ixport.register_export(:products, title: "Products", exporter: "ProductExporter")

    assert_equal [ "Products", "ProductExporter" ], [ Ixport.export_registration(:products).title, Ixport.export_registration(:products).exporter ]
  end

  test "a registered export whose exporter class does not exist raises an error naming the class" do
    Ixport.register_export(:products, title: "Products", exporter: "MissingProductExporter")

    error = assert_raises(Ixport::MissingExporter) { Ixport.check_registrations! }

    assert_includes error.message, "MissingProductExporter"
  end

  test "a host registers an export as chosen instead of fixed, with the same type of exporter" do
    Ixport.register_export(:products, title: "Products", exporter: "ProductExporter", chosen: true)

    assert Ixport.export_registration(:products).chosen
  end

  test "a registration's rule receives the person and the account and allows or refuses them" do
    Ixport.register_import(:products, title: "Products", importer: "ProductImporter", allow: ->(person, account) { person == "admin" && account == "North" })

    registration = Ixport.registration(:products)

    assert_equal [ true, false, false ], [ registration.allows?("admin", "North"), registration.allows?("rep", "North"), registration.allows?("admin", "South") ]
  end

  test "a registration with no rule is open to every signed-in person" do
    Ixport.register_export(:products, title: "Products", exporter: "ProductExporter")

    assert Ixport.export_registration(:products).allows?("rep", "North")
  end

  test "a rule can call the host's own Pundit policy to decide" do
    Ixport.register_import(:products, title: "Products", importer: "ProductImporter", allow: ->(person, account) { ProductImportPolicy.new(person, account).create? })

    assert_equal [ true, false ], [ Ixport.registration(:products).allows?("admin", "North"), Ixport.registration(:products).allows?("rep", "North") ]
  end

  test "a rule that takes a third argument receives the chosen record and allows or refuses it" do
    Ixport.register_import(:questions, title: "Questions", importer: "QuestionImporter", allow: ->(_person, account, target) { target == "#{account} quiz" })

    registration = Ixport.registration(:questions)

    assert_equal [ true, false ], [ registration.allows?("rep", "North", "North quiz"), registration.allows?("rep", "North", "South quiz") ]
  end

  test "a host registers a source by its key, its title and an access rule" do
    rule = ->(person, _account) { person == "admin" }
    Ixport.register_source(:github_move, title: "GitHub move", allow: rule)

    source = Ixport.source(:github_move)

    assert_equal [ "GitHub move", true, false ], [ source.title, source.allows?("admin", "North"), source.allows?("rep", "North") ]
  end

  test "a host registers a kind for a record class by its label, the record's name and the page it opens at" do
    Ixport.register_kind("Product", label: "Product", name: ->(product) { product.sku }, path: ->(product) { "/products/#{product.id}" })

    kind = Ixport.kind_for("Product")

    assert_equal [ "Product", "A1", "/products/7" ], [ kind.label, kind.name.call(Product.new(id: 7, sku: "A1")), kind.path.call(Product.new(id: 7, sku: "A1")) ]
  end
end
