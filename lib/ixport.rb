require "keystone_ui"
require "ixport/version"
require "ixport/configuration"
require "ixport/registrations"
require "ixport/importer"
require "ixport/exporter"
require "ixport/background_runner"
require "ixport/engine"

module Ixport
  class ImportEnded < StandardError; end

  def self.open_import(source, person:, account:)
    raise UnknownSource, "Ixport has no source registered as #{source}." unless sources.key?(source.to_sym)

    Import.create!(source: source.to_s, person: person, account: account, status: "running")
  end
end
