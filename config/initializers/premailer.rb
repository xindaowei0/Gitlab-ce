# frozen_string_literal: true

# See https://github.com/fphilipe/premailer-rails#configuration
Premailer::Rails.config.merge!(
  generate_text_part: false,
  preserve_styles: true,
  remove_comments: true,
  remove_ids: false,
  remove_scripts: false,
  output_encoding: 'US-ASCII',
  strategies: ::Rails.env.production? ? [:asset_pipeline] : [:asset_pipeline, :vite]
)

class Premailer
  module Rails
    module CSSHelper
      class << self
        private

        def find_strategy(key)
          return Gitlab::Premailer::ViteLoader if key == :vite

          super
        end
      end
    end
  end
end
