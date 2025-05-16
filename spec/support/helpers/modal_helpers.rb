# frozen_string_literal: true

module Spec
  module Support
    module Helpers
      module ModalHelpers
        # Cache modal selector for better performance
        MODAL_SELECTOR = '[role="dialog"]'

        def within_modal
          # Using page.find to ensure element is available before yielding
          # This prevents potential race conditions
          modal = page.find(MODAL_SELECTOR)

          # Execute block within the found modal context
          modal.within do
            yield
          end
        end

        def accept_gl_confirm(text = nil, button_text: 'OK')
          yield if block_given?

          within_modal do
            expect(page).to have_content(text) unless text.nil?

            click_button button_text
          end
        end
      end
    end
  end
end
