# frozen_string_literal: true

require 'net/http'
require 'json'

module Gitlab
  module GetJSON
    Error = Class.new(RuntimeError)
    HTTPError = Class.new(Error)
    JSONError = Class.new(Error)

    def http_get_json(url)
      rsp = Net::HTTP.get_response(URI.parse(url))

      unless rsp.is_a?(Net::HTTPSuccess)
        raise HTTPError, "Failed to read #{url}: #{rsp.code} #{rsp.message}"
      end

      JSON.parse(rsp.body)
    rescue JSON::ParserError
      raise "Failed to parse JSON response from #{url}"
    end
  end
end
