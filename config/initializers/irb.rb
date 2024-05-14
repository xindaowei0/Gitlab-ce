# frozen_string_literal: true

if Gitlab::Runtime.console?
  # Stop irb from writing a history file by default.
  module IrbNoHistory
    def init_config(*)
      super

      IRB.conf[:SAVE_HISTORY] = false

      # https://github.com/rails/rails/pull/46656 disables IRB
      # auto-completion by default in Rails 7.1.
      if Gem::Version.new(Rails.gem_version) >= Gem::Version.new('7.1') # rubocop:disable Style/GuardClause -- This is easier to read
        raise 'New version of Rails detected, please remove these lines'
      elsif Rails.env.production?
        IRB.conf[:USE_AUTOCOMPLETE] = false
      end
    end
  end

  IRB.singleton_class.prepend(IrbNoHistory)
end
