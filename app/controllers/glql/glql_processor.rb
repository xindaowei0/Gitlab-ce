# frozen_string_literal: true

require 'ffi'
require 'json'

module RustWrapper
  extend FFI::Library
  ffi_lib Rails.root.join('lib/glql-rust/target/release/libglql.dylib')
  attach_function :process_ffi_request, [:string], :strptr
  attach_function :deallocate_ffi_ptr, [:pointer], :void
end

module Glql
  class GlqlProcessor
    def self.process(request)
      input = {
        query: request.params["glqlQuery"],
        target: "work_items_graphql",

        # get from context
        username: "foo-bar",
        group: "",
        project: "",

        # get from config
        fields: "",
        limit: "",
        cursor_before: "",
        cursor_after: ""
      }

      result_str, result_ptr = RustWrapper.process_ffi_request(input.to_json)
      response = Gitlab::Json.parse(result_str)
      RustWrapper.deallocate_ffi_ptr(result_ptr)

      # TODO here parse response and fetch data accordingly
      {
        rawData: Gitlab::Json.parse(response["data"]),
        log: response["log"]
      }
    end
  end
end
