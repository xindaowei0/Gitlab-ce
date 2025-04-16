# frozen_string_literal: true
require "prawn"
require "prawn-svg"

module Gitlab
  module Pdf
    autoload :Header, 'gitlab/pdf/header'
    autoload :Info, 'gitlab/pdf/info'
    autoload :Spacer, 'gitlab/pdf/spacer'
    autoload :SeverityCounts, 'gitlab/pdf/severity_counts'
  end
end
