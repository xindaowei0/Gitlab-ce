# frozen_string_literal: true

class WebHook < ApplicationRecord
  include WebHooks::WebHook

  has_many :web_hook_logs
end
