# frozen_string_literal: true

JSONSchemer.configure do |config|
  config.formats['known_product_category'] = proc do |category, _format|
    File.read('config/feature_categories.yml').match?("- #{category}\n")
  end
end
