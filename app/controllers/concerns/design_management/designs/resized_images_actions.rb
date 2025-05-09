# frozen_string_literal: true

module DesignManagement
  module Designs
    module ResizedImagesActions
      include SendFileUpload
      extend ActiveSupport::Concern

      included do
        before_action :validate_size!
        before_action :validate_sha!
      end

      def show
        relation = design.actions
        relation = relation.up_to_version(version) if version
        action = relation.most_recent.first

        return render_404 unless action

        # This controller returns a 404 if the  the `size` param
        # is not one of our specific sizes, so using `send` here is safe.
        uploader = action.public_send(:"image_#{size}") # rubocop:disable GitlabSecurity/PublicSend -- reason above

        return render_404 unless uploader.file # The image has not been processed

        return unless stale?(etag: action.cache_key)

        workhorse_set_content_type!

        send_upload(uploader, attachment: design.filename)
      end

      private

      def validate_size!
        render_404 unless ::DesignManagement::DESIGN_IMAGE_SIZES.include?(size)
      end

      def validate_sha!
        render_404 if sha && version.blank?
      end

      def size
        params.permit(:id)
      end

      def version
        return if sha.blank?

        @version ||= design.versions.find_by_sha(sha) # rubocop:disable Gitlab/ModuleWithInstanceVariables -- This is only used within this module
      end
    end
  end
end
