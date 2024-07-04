# frozen_string_literal: true

module API
  module Entities
    class MarkdownUploadAdmin < Grape::Entity
      expose :id
      expose :size
      expose :filename
      expose :created_at
    end
  end
end
