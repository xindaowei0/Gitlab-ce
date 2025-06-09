# frozen_string_literal: true

module Ci
  module NewHasVariable
    extend ActiveSupport::Concern
    include Ci::HasVariable

    included do
      include Gitlab::EncryptedAttribute

      encrypts :value
    end
  end
end
