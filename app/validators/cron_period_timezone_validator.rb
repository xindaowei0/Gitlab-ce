# frozen_string_literal: true

# CronTimezoneValidator
#
# Custom validator for CronTimezone.
class CronPeriodTimezoneValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, _value)
    start_field = options.fetch(:start_field)
    end_field = options.fetch(:end_field)
    timezone_field = options.fetch(:timezone_field)

    start_parser = Gitlab::Ci::CronParser.new(record.public_send(start_field), record.public_send(timezone_field))
    end_parser = Gitlab::Ci::CronParser.new(record.public_send(end_field), record.public_send(timezone_field))

    return if start_parser.cron_timezone_valid? && end_parser.cron_timezone_valid?

    record.errors.add(attribute, 'syntax is invalid')
  end
end
