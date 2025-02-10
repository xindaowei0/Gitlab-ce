require "yaml"

module Gitlab
  module Omnibus
    module Deployment
      class Configurator
        CONFIGURATIONS_DIR = File.expand_path("../configurations", __FILE__)

        def initialize(config_name)
          @config_path = File.join(CONFIGURATIONS_DIR, "#{config_name}.yml")
        end

        def load_configuration
          YAML.load_file(@config_path)
        end

        def inject_configuration(container_name, docker_client)
          config_content = convert_to_gitlab_rb_format(load_configuration)
          docker_client.copy_to_container(container_name, "/etc/gitlab/gitlab.rb", config_content)
        end

        private

        def convert_to_gitlab_rb_format(config)
          config.map do |key, value|
            if value.is_a?(Hash)
              convert_hash_to_gitlab_rb(key, value)
            else
              "#{key} #{value.inspect}"
            end
          end.join("\n")
        end

        def convert_hash_to_gitlab_rb(prefix, hash)
          if prefix == "gitlab_rails['env']"
            "#{prefix} = #{hash.inspect}"
          else
            hash.map do |key, value|
              if value.is_a?(Hash)
                convert_hash_to_gitlab_rb("#{prefix}['#{key}']", value)
              else
                "#{prefix}['#{key}'] = #{value.inspect}"
              end
            end.join("\n")
          end
        end
      end
    end
  end
end