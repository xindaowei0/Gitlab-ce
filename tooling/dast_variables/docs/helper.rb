# frozen_string_literal: true

require 'gitlab/utils/strong_memoize'

module Tooling
  module DastVariables
    module Docs
      module Helper
        TABLE_HEADER = <<~MD
          | CI/CD variable | Type | Example | Description |
          | :------------- | :--- | ------- | :---------- |
        MD

        def render_variables_table(source_file)
          variables = Gitlab::Json.parse(
            File.read(source_file)
          )

          "#{TABLE_HEADER}#{variables.map { |key, variable| render_variable(key, variable) }.join("\n")}\n"
        end

        def render_variable(key, variable)
          render_row(
            "`#{key}`",
            render_type(variable['type']),
            "`#{variable['example']}`",
            variable['description']
          )
        end

        def render_type(type)
          case type
          when 'Duration string' then '[Duration string](https://pkg.go.dev/time#ParseDuration)'
          when 'selector' then '[selector](authentication.md#finding-an-elements-selector)'
          else type
          end
        end

        def render_row(*values)
          "| #{values.map { |val| val.to_s.squish }.join(' | ')} |"
        end
      end
    end
  end
end
