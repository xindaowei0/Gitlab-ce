# frozen_string_literal: true

module Gitlab
  module Pdf
    autoload :Header, 'gitlab/pdf/header'
    autoload :Info, 'gitlab/pdf/info'
    autoload :Spacer, 'gitlab/pdf/spacer'
    autoload :SeverityCounts, 'gitlab/pdf/severity_counts'
    autoload :Table, 'gitlab/pdf/table'
    autoload :VulnerabilityTrendChart, 'gitlab/pdf/vulnerability_trend_chart'
  end
end
