# frozen_string_literal: true

return if Rails.env.production?

Gitlab::Logging::FieldStandard.inject!
