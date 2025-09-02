module GrapeOpenapiGenerator
  class Configuration
    attr_accessor :title, :version, :description, :terms_of_service,
                  :contact, :license, :servers, :security_schemes,
                  :default_responses, :output_format, :output_path,
                  :include_grape_validations, :tag_name_transformer

    def initialize
      @title = "API Documentation"
      @version = "4"
      @description = "An OpenAPI definition for the GitLab REST API.
    Few API resources or endpoints are currently included.
    The intent is to expand this to match the entire Markdown documentation of the API:
    <https://docs.gitlab.com/ee/api/>. Contributions are welcome.

    When viewing this on gitlab.com, you can test API calls directly from the browser
    against the `gitlab.com` instance, if you are logged in.
    The feature uses the current [GitLab session cookie](https://docs.gitlab.com/ee/api/#session-cookie),
    so each request is made using your account.

    Instructions for using this tool can be found in [Interactive API Documentation](https://docs.gitlab.com/ee/api/openapi/openapi_interactive.html)"
      @terms_of_service = "https://about.gitlab.com/terms/"
      @contact = {}
      @license = { name: "CC BY-SA 4.0", url: 'https://gitlab.com/gitlab-org/gitlab/-/blob/master/LICENSE' }
      @servers = [{ url: "http://localhost:3000/api/v4/", description: "Development server" }]
      @security_schemes = {
        "api_key": {
          "type": "http",
          "name": "PRIVATE-TOKEN",
          "in": "header",
          "scheme": "bearer"
        }
      }
      @default_responses = {}
      @output_format = :json
      @output_path = "openapi3-dev.json"
      @include_grape_validations = true
      @tag_name_transformer = ->(name) { name.to_s.humanize }
    end
  end
end
