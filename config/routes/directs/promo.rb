# frozen_string_literal: true

direct :promo do
  "https://#{::Gitlab::Saas.promo_host}"
end

direct :promo_pricing do
  Addressable::URI.join(promo_url, '/pricing').to_s
end
