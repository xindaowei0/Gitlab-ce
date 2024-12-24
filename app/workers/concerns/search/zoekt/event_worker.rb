# frozen_string_literal: true

module Search
  module Zoekt
    module EventWorker
      extend ActiveSupport::Concern

      included do
        include Search::Worker

        pause_control :zoekt
      end

      private

      def logger
        ::Search::Zoekt::Logger.build
      end
    end
  end
end
