# frozen_string_literal: true

module Ixport
  class CreatedRecordsController < ApplicationController
    before_action :find_import

    def show
      @label = CreatedRecord.kind_label_for(params[:id])
      @created_records = @import.created_records.where(record_type: params[:id]).includes(:record).order(:id)
    end
  end
end
