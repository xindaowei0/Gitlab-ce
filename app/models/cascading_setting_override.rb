# frozen_string_literal: true

class CascadingSettingOverride < ApplicationRecord # rubocop:disable Gitlab/NamespacedClass -- This class represent namespace or instance-level overwrites
  belongs_to :namespace
  belongs_to :project

  validates :key, inclusion: { in: %w[duo_features_enabled] }
end
