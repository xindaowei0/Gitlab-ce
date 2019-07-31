# frozen_string_literal: true

module Ci
  class BuildNeed < ApplicationRecord
    belongs_to :build, class_name: "Ci::Build", foreign_key: :build_id, inverse_of: :needs
  
    scope :scoped_build, -> { where('ci_builds.id=ci_build_needs.build_id') }
  end
end
