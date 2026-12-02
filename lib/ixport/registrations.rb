# frozen_string_literal: true

module Ixport
  module AccessRule
    def allows?(person, account, target = nil)
      return true if allow.nil?
      return allow.call(person, account) if allow.arity == 2

      allow.call(person, account, target)
    end
  end

  Registration = Struct.new(:key, :title, :importer, :allow, :refuse_whole_file, keyword_init: true) { include AccessRule }
  ExportRegistration = Struct.new(:key, :title, :exporter, :chosen, :allow, keyword_init: true) { include AccessRule }
  SourceRegistration = Struct.new(:key, :title, :allow, keyword_init: true) { include AccessRule }
  KindRegistration = Struct.new(:label, :name, :path, keyword_init: true)

  class MissingImporter < StandardError; end
  class MissingExporter < StandardError; end
  class UnknownSource < StandardError; end

  def self.register_import(key, title:, importer:, allow: nil, refuse_whole_file: false)
    registrations[key.to_sym] = Registration.new(key: key.to_sym, title: title, importer: importer.to_s, allow: allow, refuse_whole_file: refuse_whole_file)
  end

  def self.registration(key)
    registrations.fetch(key.to_sym)
  end

  def self.registrations
    @registrations ||= {}
  end

  def self.check_registrations!
    registrations.each_value do |registration|
      next if registration.importer.safe_constantize

      raise MissingImporter, "Ixport import #{registration.key} names the importer #{registration.importer}, which does not exist."
    end
    export_registrations.each_value do |registration|
      next if registration.exporter.safe_constantize

      raise MissingExporter, "Ixport export #{registration.key} names the exporter #{registration.exporter}, which does not exist."
    end
  end

  def self.register_export(key, title:, exporter:, chosen: false, allow: nil)
    export_registrations[key.to_sym] = ExportRegistration.new(key: key.to_sym, title: title, exporter: exporter.to_s, chosen: chosen, allow: allow)
  end

  def self.export_registration(key)
    export_registrations.fetch(key.to_sym)
  end

  def self.export_registrations
    @export_registrations ||= {}
  end

  def self.register_source(key, title:, allow: nil)
    sources[key.to_sym] = SourceRegistration.new(key: key.to_sym, title: title, allow: allow)
  end

  def self.source(key)
    sources.fetch(key.to_sym)
  end

  def self.sources
    @sources ||= {}
  end

  def self.register_kind(record_class, label:, name:, path:)
    kinds[record_class.to_s] = KindRegistration.new(label: label, name: name, path: path)
  end

  def self.kind_for(record_type)
    kinds[record_type.to_s]
  end

  def self.kinds
    @kinds ||= {}
  end

  def self.reset_registrations!
    @registrations = {}
    @export_registrations = {}
    @sources = {}
    @kinds = {}
  end
end
