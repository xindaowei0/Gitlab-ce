# frozen_string_literal: true

module Todos
  class DeleteAllDoneWorker
    include ApplicationWorker

    data_consistency :sticky
    idempotent!

    sidekiq_options retry: 3
    include TodosDestroyerQueue

    def perform(user_id)
      ::Todos::Destroy::AllDoneService.new(user_id).execute
    end
  end
end
