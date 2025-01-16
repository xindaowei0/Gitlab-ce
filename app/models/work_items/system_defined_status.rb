# frozen_string_literal: true

module WorkItems
  class SystemDefinedStatus
    include ActiveModel::Model
    include ActiveModel::Attributes
    include GlobalID::Identification

    CATEGORIES = {
      triage: 1,
      to_do: 2,
      in_progress: 3,
      done: 4,
      cancelled: 5
    }.freeze

    CATEGORY_ICONS = {
      triage: 'status-neutral',
      to_do: 'status-waiting',
      in_progress: 'status-running',
      done: 'status-success',
      cancelled: 'status-cancelled'
    }.freeze

    STATUSES = [
      {
        id: 1,
        name: 'To do',
        color: '#535158',
        category: :to_do,
        default_open: true
      },
      {
        id: 2,
        name: 'In progress',
        color: '#0b5cad',
        category: :in_progress
      },
      {
        id: 3,
        name: 'Done',
        color: '#23663b',
        category: :done,
        default_closed: true
      },
      {
        id: 4,
        name: "Won't do",
        color: '#ae1901',
        category: :cancelled
      },
      {
        id: 5,
        name: 'Duplicate',
        color: '#ae1901',
        category: :cancelled,
        default_duplicated: true,
        position: 10
      },
      {
        id: 6,
        name: 'Satisfied',
        color: '#ae1901',
        category: :done,
        work_item_type_base_type: :requirement
      }
    ].freeze

    attribute :id, :integer
    attribute :name, :string
    attribute :color, :string
    attribute :category
    attribute :work_item_type_base_type
    attribute :position, :integer, default: 0
    attribute :default_open, :boolean, default: false
    attribute :default_closed, :boolean, default: false
    attribute :default_duplicated, :boolean, default: false

    @instances = []

    class << self
      def of_work_item_base_type(base_type)
        type_scoped = where(work_item_type_base_type: base_type)
        return type_scoped if type_scoped.any?

        global
      end

      def global
        where(work_item_type_base_type: nil)
      end

      def find(id)
        @instances[id] ||= STATUSES.find { |status| status[:id] == id }&.then do |status_data|
          new(status_data)
        end
      end

      def all
        STATUSES.map { |data| new(data) }
      end

      def where(**conditions)
        all.select { |status| status.matches?(conditions) }
      end

      def find_by(**conditions)
        all.find { |status| status.matches?(conditions) }
      end

      def find_by_base_type_and_name(work_item_type_base_type:, name:)
        of_work_item_base_type(work_item_type_base_type).find do |status|
          status.name.downcase == name.downcase
        end
      end
    end

    def icon_name
      CATEGORY_ICONS[category]
    end

    def matches?(conditions)
      conditions.all? do |attribute, value|
        if value.is_a?(Array)
          value.include?(public_send(attribute))
        else
          public_send(attribute) == value
        end
      end
    end

    def inspect
      "#<#{self.class} #{attributes.map { |k, v| "#{k}: #{v.inspect}" }.join(', ')}>"
    end
  end
end
