# frozen_string_literal: true

#
# Validation pattern follows config/initializers/validate_cell_config.rb

ValidationError = Class.new(StandardError) unless defined?(ValidationError)

print_error = ->(error_message) do
  message = error_message
  message += <<~MESSAGE if Gitlab.dev_or_test_env?

    Make sure your development environment is up to date.
    For example, on GDK, run: gdk update
  MESSAGE

  raise ValidationError, message
end

if Gitlab.config.iam_auth_service.enabled
  print_error.call("IAM Auth Service URL is not set.") if Gitlab.config.iam_auth_service.url.blank?
  print_error.call("IAM Auth Service Issuer is not set.") if Gitlab.config.iam_auth_service.issuer.blank?
  print_error.call("IAM Auth Service Audience is not set.") if Gitlab.config.iam_auth_service.audience.blank?

  begin
    issuer_uri = URI.parse(Gitlab.config.iam_auth_service.issuer)
    unless issuer_uri.scheme.present?
      print_error.call("IAM Auth Service Issuer must include a scheme (http:// or https://).")
    end

    print_error.call("IAM Auth Service Issuer must include a host.") unless issuer_uri.host.present?
  rescue URI::InvalidURIError => e
    print_error.call("IAM Auth Service Issuer is invalid: #{e.message}")
  end

  if Rails.env.production?
    issuer_uri = URI.parse(Gitlab.config.iam_auth_service.issuer)
    if issuer_uri.scheme != 'https'
      Gitlab::AppLogger.warn(
        message: 'IAM Auth Service Issuer should use HTTPS in production',
        issuer: Gitlab.config.iam_auth_service.issuer,
        scheme: issuer_uri.scheme
      )
    end
  end
end
