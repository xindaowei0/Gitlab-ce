module QA
  module Page
    module Validatable
      PageValidationError = Class.new(StandardError)

      def validate_elements_present!
        elements.each do |element|
          if element.required?
            base_page = self.new
            # TODO: this wait needs to be replaced by the wait class
            unless base_page.using_wait_time(10) { base_page.page.has_selector?(element.selector_css) }
              raise Validatable::PageValidationError, "#{element.name} did not appear on #{self.name} as expected"
            end
          end
        end
      end
    end
  end
end
