# frozen_string_literal: true

class TestWorker
  include ApplicationWorker

  def perform
    Import::Framework::Logger.info(message: "Performing the job...")

    30.times do
      if Gitlab::SidekiqQuietState.instance.quiet?
        Import::Framework::Logger.info(message: "Job stopping early due to quiet mode.")

        TestWorker.perform_in(30.seconds)

        return
      else
        Import::Framework::Logger.info(message: "Processing job...")
        sleep(1)
      end
    end

    Import::Framework::Logger.info(message: "Job completed successfully.")
  end
end
