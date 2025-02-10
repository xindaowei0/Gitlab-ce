# frozen_string_literal: true

require "socket"

module Gitlab
  module Omnibus
    module Commands
      module Subcommands
        class Deployment < Command
          DEFAULT_OMNIBUS_RELEASE_NAME = "gitlab/gitlab-ee:latest"

          class << self

            def method_added(name)
              # TODO: Add common options here

              super
            end
          end

          desc "docker [NAME]", "Create Omnibus deployment on a docker container where NAME is GitLab Omnibus release. " \
            "Default: #{DEFAULT_OMNIBUS_RELEASE_NAME}"
          option :gitlab_domain,
            desc: "Domain for deployed app, default to (your host IP).nip.io",
            type: :string
          option :omnibus_settings,
            desc: "Omnibus instance settings",
            type: :string,
            default: "default"
          option :host_http_port,
            desc: "Host HTTP port for gitlab",
            type: :numeric,
            default: 80
          option :host_https_port,
            desc: "Host HTTPS port for gitlab",
            type: :numeric,
            default: 443
          option :host_ssh_port,
            desc: "Host ssh port for gitlab",
            type: :numeric,
            default: 22
          option :admin_password,
            desc: "Admin password for gitlab, defaults to password commonly used across development environments",
            type: :string,
            default: "5iveL!fe"

          def docker(image = DEFAULT_OMNIBUS_RELEASE_NAME)
            configuration_args = symbolized_options.slice(
              :name,
              :gitlab_domain,
              :host_http_port,
              :host_https_port,
              :host_ssh_port,
              :admin_password,
              :omnibus_settings
            )

            installation(image, configuration_args).create
          end

          private

          def installation(image, configuration)
            Omnibus::Deployment::Installation.new(
              image, configuration: configuration,
              **symbolized_options.slice(:name, :gitlab_domain, :host_http_port, :host_https_port, :host_ssh_port, :admin_password, :omnibus_settings)
            )
          end

          def symbolized_options
            @symbolized_options ||= super.tap do |opts|
              next unless opts[:gitlab_domain].nil?

              opts.merge!({ gitlab_domain: "gitlab.#{Socket.ip_address_list.detect(&:ipv4_private?).ip_address}.nip.io" })
            end
          end
        end
      end
    end
  end
end
