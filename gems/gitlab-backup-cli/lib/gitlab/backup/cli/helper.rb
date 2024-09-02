# frozen_string_literal: true

module Gitlab
  module Backup
    module Cli
      module Helper
        def compress_cmd
          if ENV['COMPRESS_CMD'].present?
            Output.print_info "Using custom COMPRESS_CMD '#{ENV['COMPRESS_CMD']}'"
            Output.print_info "Ignoring GZIP_RSYNCABLE" if ENV['GZIP_RSYNCABLE'] == 'yes'
            ENV['COMPRESS_CMD']
          elsif ENV['GZIP_RSYNCABLE'] == 'yes'
            "gzip --rsyncable -c -1"
          else
            "gzip -c -1"
          end
        end

        def decompress_cmd
          if ENV['DECOMPRESS_CMD'].present?
            Output.print_info "Using custom DECOMPRESS_CMD '#{ENV['DECOMPRESS_CMD']}'"
            ENV['DECOMPRESS_CMD']
          else
            "gzip -cd"
          end
        end
      end
    end
  end
end
