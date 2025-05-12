# frozen_string_literal: true

# Initialize SignOz settings
Settings['gitlab'] ||= {}
Settings.gitlab['signoz_url'] ||= ENV['SIGNOZ_URL'] || 'http://localhost:3301/'
Settings.gitlab['signoz_email'] ||= ENV['SIGNOZ_EMAIL']
Settings.gitlab['signoz_password'] ||= ENV['SIGNOZ_PASSWORD']
