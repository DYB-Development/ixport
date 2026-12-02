# frozen_string_literal: true

module Ixport
  class CreatedRecord < ApplicationRecord
    self.table_name = "ixport_created_records"

    belongs_to :import
    belongs_to :record, polymorphic: true, optional: true
  end
end
