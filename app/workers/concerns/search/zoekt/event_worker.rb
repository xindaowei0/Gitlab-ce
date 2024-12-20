# frozen_string_literal: true

module Search
  module Zoekt
    module EventWorker
      extend ActiveSupport::Concern

      included do
        include Search::Worker

        pause_control :zoekt
        sidekiq_options retry: 1
      end
    end
  end
end
