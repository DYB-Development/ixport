# frozen_string_literal: true

module Ixport
  class ImportsController < ApplicationController
    before_action :find_registration, only: %i[new create]
    before_action :find_import, only: :show
    before_action :find_fields, only: %i[new create]

    def index
      @registrations = Ixport.registrations.values.select { |registration| allowed?(registration) }
      sources = Ixport.sources.values.select { |source| allowed?(source) }
      @imports = Import.where(person: ixport_person, account: ixport_account)
                       .merge(Import.where(key: @registrations.map { |registration| registration.key.to_s }).or(Import.where(source: sources.map { |source| source.key.to_s })))
                       .order(created_at: :desc).with_attached_file.includes(:refusals)
      @created_counts = CreatedRecord.where(import: @imports).group(:import_id).count
    end

    def new
    end

    def show
      redirect_to import_preview_path(@import) if @import.status == "pending"
    end

    def create
      import = Import.new(key: @registration.key, person: ixport_person, account: ixport_account, target: @target, file: params[:file])
      if import.save
        redirect_to import_mapping_path(import)
      else
        @error = import.errors[:file].first
        render :new, status: :unprocessable_entity
      end
    end

    private

    def find_registration
      @registration = Ixport.registrations[params[:key].to_s.to_sym]
      @target = chosen_target
      head :not_found unless @registration && (@target || params[:target].blank?) && allowed?(@registration, @target)
    end

    def find_fields
      @fields = @registration.importer.constantize.fields
    end

    def chosen_target
      GlobalID::Locator.locate(params[:target]) if params[:target].present?
    rescue ActiveRecord::RecordNotFound, NameError
      nil
    end
  end
end
