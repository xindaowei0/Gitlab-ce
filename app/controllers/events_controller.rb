# frozen_string_literal: true

class EventsController < ActionController::Metal
  include AbstractController::Callbacks
  include ActionController::Rendering

  def forward
    # Read raw request body without parsing
    event_data = request.raw_post

    # Asynchronously forward the event
    Thread.new do
      forward_to_destination(event_data)
    end

    # Return immediately
    self.response_body = ''
    self.status = 200
  end

  private

  def forward_to_destination(data)
    Rails.logger.info("Forwarding #{data}")
    uri = URI('http://localhost:9091/com.snowplowanalytics.snowplow/tp2')
    http = Net::HTTP.new(uri.host, uri.port)
    #http.use_ssl = uri.scheme == 'https'

    # Reuse HTTP connection
    http.start do |client|
      request = Net::HTTP::Post.new(uri.path)
      request.content_type = 'application/json'
      request.body = data
      request.content_type = 'application/json'

      client.request(request)
    end
  rescue => e
    # Log error but don't halt processing
    Rails.logger.error("Failed to forward event: #{e.message}")
  end
end
