# frozen_string_literal: true

module Ixport
  module ImportsHelper
    def import_step_path(import)
      case import.step
      when :result then import_path(import)
      when :preview then import_preview_path(import)
      else import_mapping_path(import)
      end
    end

    def import_time(time)
      time.strftime("%b %-d, %Y %-l:%M %p")
    end

    def past_import_row(import, created_count)
      {
        import: import,
        source: tag.span(import.title, data: { import_title: true }),
        file: (tag.span(import.file.filename.to_s, data: { file_name: true }) if import.file.attached?),
        status: past_import_status(import),
        made: tag.span(import.created_at.strftime("%b %-d, %Y"), data: { made_on: true }),
        **past_import_counts(import, created_count)
      }
    end

    private

    def past_import_status(import)
      status = tag.span(import.status.capitalize, data: { status: true })
      return status unless import.stopped?

      safe_join([ status, " ", ui_badge(label: tag.span("Needs to be finished", data: { needs_finishing: true }), variant: :warning) ])
    end

    def past_import_counts(import, created_count)
      return { added: tag.span(created_count, data: { added: true }) } if import.source
      return {} unless import.finished?

      {
        added: tag.span(import.added_count, data: { added: true }),
        updated: tag.span(import.updated_count, data: { updated: true }),
        refused: tag.span(import.refusals.size, data: { refused: true })
      }
    end
  end
end
