# frozen_string_literal: true

module Gitlab
  module ImportExport
    class Config
      # Returns a Hash of the YAML file, including EE specific data if EE is
      # used.
      def to_h
        hash = parse_yaml
        ee_hash = hash.delete('ee')

        if merge? && ee_hash
          # join all arrays
          hash.deep_merge!(ee_hash) do |this_val, other_val|
            this_val.to_a.concat(other_val.to_a)
          end
        end

        hash
      end

      private

      def merge?
        Gitlab.ee?
      end

      def parse_yaml
        YAML.load_file(Gitlab::ImportExport.config_file)
      end
    end
  end
end
