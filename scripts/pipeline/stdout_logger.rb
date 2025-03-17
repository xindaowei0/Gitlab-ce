# frozen_string_literal: true

require 'logger'

class StdoutLogger
  class << self
    def logger
      @logger ||= begin
        logger = Logger.new($stderr)
        logger.level = Logger::INFO
        logger.formatter = proc do |severity, _, _, msg|
          color = case severity
                  when 'ERROR' then "\033[0;31m" # Red
                  when 'INFO' then "\033[0;33m"  # Yellow
                  else "\033[0m"                 # Default
                  end

          "#{color}#{msg}\033[0m\n"
        end
        logger
      end
    end

    def error(message)
      logger.error(message)
    end

    def info(message)
      logger.info(message)
    end

    def warn(message)
      logger.warn(message)
    end

    def debug(message)
      logger.debug(message)
    end
  end
end
