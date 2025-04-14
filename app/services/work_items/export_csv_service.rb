# frozen_string_literal: true

module WorkItems
  class ExportCsvService < ExportCsv::BaseService
    include Gitlab::Routing.url_helpers
    include GitlabRoutingHelper

    NotAvailableError = StandardError.new('This feature is currently behind a feature flag and it is not available.')

    def csv_data
      raise NotAvailableError unless Feature.enabled?(:import_export_work_items_csv, resource_parent)

      super
    end

    def email(mail_to_user)
      Notify.export_work_items_csv_email(mail_to_user, resource_parent, csv_data, csv_builder.status).deliver_now
    end

    private

    def associations_to_preload
      [:project, { work_item_type: :enabled_widget_definitions }, :author]
    end

    def header_to_value_hash
      {
        'ID' => 'id',
        'IID' => 'iid',
        'Title' => 'title',
        'Description' => ->(work_item) { get_widget_value_for(work_item, :description) },
        'Type' => ->(work_item) { work_item.work_item_type.name },
        'URL' => ->(work_item) { work_item_url(work_item) },
        'Author' => 'author_name',
        'Author Username' => ->(work_item) { work_item.author&.username },
        'State' => ->(work_item) { work_item.closed? ? 'Closed' : 'Open' },
        'Assignee' => ->(work_item) { get_widget_value_for(work_item, :assignees)&.map(&:name).join(', ') },
        'Assignee Username' => ->(work_item) { get_widget_value_for(work_item, :assignees)&.map(&:username).join(', ') },
        'Confidential' => ->(work_item) { work_item.confidential? ? 'Yes' : 'No' },
        'Locked' => ->(work_item) { get_widget_value_for(work_item, :notes, :discussion_locked) },
        'Start Date' => ->(work_item) { get_widget_value_for(work_item, :start_and_due_Date, :start_date)&.to_fs(:csv) },
        'Due Date' => ->(work_item) { get_widget_value_for(work_item, :start_and_due_Date, :due_date)&.to_fs(:csv) },
        'Created At' => ->(work_item) { work_item.created_at&.to_fs(:csv) },
        'Updated At' => ->(work_item) { work_item.updated_at&.to_fs(:csv) },
        'Closed At' => ->(work_item) { work_item.closed_at&.to_fs(:csv) },
        'Milestone' => ->(work_item) { get_widget_value_for(work_item, :milestone)&.title },
        'Labels' => ->(work_item) { get_widget_value_for(work_item, :labels)&.map(&:title).join(', ') },
        'Time Estimate' => ->(work_item) { get_widget_value_for(work_item, :time_tracking, :human_time_estimate) },
        'Time Spent' => ->(work_item) { get_widget_value_for(work_item, :time_tracking, :human_total_time_spent) },
        'Parent ID' => ->(work_item) { get_widget_value_for(work_item, :hierarchy, :parent)&.id },
        'Parent IID' => ->(work_item) { get_widget_value_for(work_item, :hierarchy, :parent)&.iid },
        'Parent Title' => ->(work_item) { get_widget_value_for(work_item, :hierarchy, :parent)&.title }
      }
    end

    def get_widget_value_for(work_item, widget_name, attr = nil)
      widget = work_item.get_widget(widget_name)
      field = attr.nil? ? widget_name : attr

      widget.try(field)
    end
  end
end

WorkItems::ExportCsvService.prepend_mod
