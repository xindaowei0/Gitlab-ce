# frozen_string_literal: true

desc "Compile breaking changes windows into a single markdown file"
task :compile_breaking_windows do
  require 'yaml'
  require 'date'

  output_file = 'doc/update/breaking_window.md'
  deprecations_path = 'data/deprecations'
  target_milestone = '18.0'

  windows = {
    '1' => { date: 'May 15, 2025', time: '2-4pm Pacific Time', changes: [] },
    '2' => { date: 'June 12, 2025', time: '10am-12pm Pacific Time', changes: [] },
    '3' => { date: 'July 24, 2025', time: '1-3pm Pacific Time', changes: [] }
  }

  Dir.glob("#{deprecations_path}/*.yml").each do |file|
    deprecations = YAML.safe_load(File.read(file), permitted_classes: [Date], symbolize_names: true)
    deprecations = [deprecations] unless deprecations.is_a?(Array)

    deprecations.each do |deprecation|
      next unless deprecation[:removal_milestone] == target_milestone

      next unless deprecation[:breaking_change] == true

      window = deprecation[:window]
      next unless window && windows.key?(window)

      windows[window][:changes] << deprecation
    end
  end

  File.open(output_file, 'w') do |file|
    file.puts "# Breaking change windows"
    file.puts
    file.puts "GitLab.com has breaking changes that will be deployed during the following windows."
    file.puts

    windows.each do |window, data|
      file.puts "## Window #{window}"
      file.puts
      file.puts "This window takes place on #{data[:date]} from #{data[:time]}."
      file.puts
      file.puts "| Breaking change | Stage |"
      file.puts "|-----------------|-------|"
      data[:changes].each do |deprecation|
        title = deprecation[:title]
        issue_url = deprecation[:issue_url]
        stage = deprecation[:stage]&.capitalize
        file.puts "| [#{title}](#{issue_url}) | #{stage} |"
      end
      file.puts
    end
  end

  puts "Breaking windows markdown file generated at #{output_file}"
end
