# frozen_string_literal: true

module Ixport
  class CreatedRecord < ApplicationRecord
    self.table_name = "ixport_created_records"

    belongs_to :import
    belongs_to :record, polymorphic: true, optional: true

    def kind_label
      kind ? kind.label : record_type
    end

    def name
      kind ? kind.name.call(record) : "#{record_type} #{record_id}"
    end

    def path
      kind&.path&.call(record)
    end

    private

    def kind
      Ixport.kind_for(record_type)
    end
  end
end
