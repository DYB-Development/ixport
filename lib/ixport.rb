require "keystone_ui"
require "ixport/version"
require "ixport/configuration"
require "ixport/registrations"
require "ixport/importer"
require "ixport/exporter"
require "ixport/background_runner"
require "ixport/engine"

module Ixport
  def self.open_import(source, person:, account:)
    Import.create!(source: source.to_s, person: person, account: account, status: "running")
  end
end
