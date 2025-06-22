# frozen_string_literal: true

module Ai
  module DuoCatalog
    class DuoCatalogServersSyncWorker
      include ApplicationWorker

      data_consistency :sticky
      idempotent!
      sidekiq_options retry: 3

      API_BASE_URL = 'http://localhost:8080/v0'
      DEFAULT_LIMIT = 100

      def perform(organization_name)
        @organization = Organizations::Organization.find_by_path(organization_name)

        unless @organization
          logger.error("Organization not found: #{organization_name}")
          return
        end

        fetch_and_sync_servers
      end

      private

      def fetch_and_sync_servers
        cursor = nil

        loop do
          response = fetch_servers(cursor)

          servers = response['servers']

          break if servers.blank?

          servers.each do |server_data|
            sync_server(server_data)
          end

          cursor = response.dig('metadata', 'next_cursor')
          break if cursor.blank?
        end
      end

      def fetch_servers(cursor = nil)
        url = "#{API_BASE_URL}/servers"
        params = { limit: DEFAULT_LIMIT }
        params[:cursor] = cursor if cursor.present?

        response = Gitlab::HTTP.get(url, query: params)

        if response.success?
          Gitlab::Json.parse(response.body)
        else
          logger.error("Failed to fetch servers: #{response.code} - #{response.body}")
          { 'servers' => [] }
        end
      rescue StandardError => e
        logger.error("Error fetching servers: #{e.message}")
        { 'servers' => [] }
      end

      def fetch_server_details(server_id)
        url = "#{API_BASE_URL}/servers/#{server_id}"

        response = Gitlab::HTTP.get(url)

        if response.success?
          Gitlab::Json.parse(response.body)
        else
          logger.error("Failed to fetch server details for #{server_id}: #{response.code} - #{response.body}")
          nil
        end
      rescue StandardError => e
        logger.error("Error fetching server details for #{server_id}: #{e.message}")
        nil
      end

      def sync_server(server_data)
        server_id = server_data['id']
        return unless server_id.present?

        server_details = fetch_server_details(server_id)
        return unless server_details.present?

        ApplicationRecord.transaction do
          server = find_or_create_server(server_id, server_details)
          sync_server_version(server, server_details) if server.present?
        end
      end

      def find_or_create_server(server_id, server_details)
        # rubocop:disable CodeReuse/ActiveRecord -- POC
        server = DuoCatalogServer.find_or_initialize_by(server_id: server_id, organization: @organization)
        # rubocop:enable CodeReuse/ActiveRecord

        server.server_name = server_details['name']
        server.description = server_details['description']
        server.repository = server_details.dig('repository', 'url') || ''

        if server.save
          logger.info("Server #{server_id} #{server.new_record? ? 'created' : 'updated'}")
          server
        else
          logger.error("Failed to save server #{server_id}: #{server.errors.full_messages.join(', ')}")
          nil
        end
      end

      def sync_server_version(server, server_details)
        version_detail = server_details['version_detail']
        return unless version_detail.present?

        version_string = version_detail['version']
        # rubocop:disable CodeReuse/ActiveRecord -- POC
        version = server.versions.find_or_initialize_by(version_string: version_string)
        # rubocop:enable CodeReuse/ActiveRecord

        version.release_date = version_detail['release_date']
        version.is_latest = version_detail['is_latest']
        version.definition = server_details.to_json

        if version.save
          logger.info(
            "Version #{version_string} for server #{server.server_id} #{version.new_record? ? 'created' : 'updated'}")
        else
          logger.error(
            "Failed to save version #{version_string} : #{version.errors.full_messages.join(', ')}")
        end
      end
    end
  end
end
