# frozen_string_literal: true

module DesignManagement
  module Designs
    module RawImagesActions
      include SendsBlob
      extend ActiveSupport::Concern

      def show
        blob = design_repository.blob_at(ref, design.full_path)

        send_blob(design_repository, blob, inline: false, allow_caching: container.public?)
      end

      private

      def design_repository
        @design_repository ||= container.design_repository
      end

      def ref
        sha || design_repository.root_ref
      end
    end
  end
end
