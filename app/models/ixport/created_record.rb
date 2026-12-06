# frozen_string_literal: true

module Ixport
  class CreatedRecord < ApplicationRecord
    self.table_name = "ixport_created_records"

    belongs_to :import
    belongs_to :record, polymorphic: true, optional: true

    def self.kind_label_for(record_type)
      Ixport.kind_for(record_type)&.label || record_type
    end

    def kind_label
      self.class.kind_label_for(record_type)
    end

    def name
      return "#{record_type} #{record_id} (deleted)" unless record
      return "#{record_type} #{record_id}" unless kind

      kind.name.call(record)
    end

    def path
      kind.path.call(record) if kind && record
    end

    private

    def kind
      Ixport.kind_for(record_type)
    end
  end
end
