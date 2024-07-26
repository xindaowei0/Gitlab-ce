# frozen_string_literal: true

# ThrottledTouch can be used to throttle the number of updates triggered by
# calling "touch" on an ActiveRecord model.
module ThrottledTouch
  # The amount of time to wait before "touch" can update a record again.
  TOUCH_INTERVAL = 1.minute

  # Throttle touch method to call it once within an interval
  #
  # When a record is touched by being a belongs_to association of a record that changed
  # the `touch_later` method is called:
  #
  # https://github.com/rails/rails/blob/v7.1.1/activerecord/lib/active_record/associations/builder/belongs_to.rb#L60
  #
  # However, it means that `updated_at` method is not always present, so the previous value of `updated_at` should
  # be examined to correctly call `super` when necessary
  def touch(*args, **kwargs)
    last_updated_at =
      if @_new_record_before_last_commit || !@_skip_dirty_tracking # rubocop:disable Gitlab/ModuleWithInstanceVariables -- This module overrides a method that contains instance variables
        updated_at
      else
        updated_at_previously_was
      end

    return super unless last_updated_at

    super if (Time.zone.now - last_updated_at) > TOUCH_INTERVAL
  end
end
