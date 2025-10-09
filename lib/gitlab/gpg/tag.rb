# frozen_string_literal: true

module Gitlab
  module Gpg
    class Tag < Gitlab::SignedTag
      include Gitlab::Utils::StrongMemoize

      def signature
        super

        Gpg::Signature.new(signature_text, signed_text, nil, @tag.user_email)
      end
      strong_memoize_attr :signature

      def attributes
        signature.attributes.merge(
          project: @repository.container,
          object_name: @tag.id
        )
      end

      def signature_class
        ::Repositories::Tags::GpgSignature
      end
    end
  end
end
