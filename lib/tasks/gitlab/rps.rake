# frozen_string_literal: true

# RPS rake task

namespace :gitlab do
  git_push_shell = []
  git_pull_shell = []
  git_push_nginx = []
  git_pull_nginx = []
  api_calls_nginx = []
  web_calls_nginx = []

  def get_time_from_nginx_log(lines)
    times = []
    lines.each do |line|
      times << line.split("[").last.split("]").first.split(" ").first.split(":")[1..].join(":")
          rescue NoMethodError
    end
    times
  end

  def get_time_from_json_log(lines)
    times = []
    lines.each do |line|
      times << line["time"].split("Z").first.split("T")[1..].join(":")
          rescue NoMethodError => e
            puts e
    end
    times
  end

  def calculate_rps(nginx_lines = [], shell_lines = [])
    times = []
    shell_times = get_time_from_json_log(shell_lines) unless shell_lines.empty?
    nginx_times = get_time_from_nginx_log(nginx_lines) unless nginx_lines.empty?

    (times << shell_times << nginx_times).flatten!
    time_hash = times.compact.tally

    # Calculating statistics
    time_values = time_hash.values
    mean = time_values.sum(0.0) / time_values.size
    sum = time_values.sum(0.0) { |element| (element - mean)**2 }
    variance = sum / (time_values.size - 1)
    Math.sqrt(variance)

    begin
      mean.nan? ? 0 : mean.round(1).to_s

      if mean.nan?
        0
      else
        "RPS: #{mean.round(1)} #{pm.encode('utf-8')} #{standard_deviation.round(1)}, mode: #{time_values.mode} "
      end
    rescue ZeroDivisionError
    end
  end

  desc 'GitLab | Calculate Rails RPS'
  task rps: :gitlab_environment do |_t|
    require 'json'
    warn_user_is_not_gitlab

    files = ["/var/log/gitlab/nginx/gitlab_access.log", "/var/log/gitlab/gitlab-shell/gitlab-shell.log"]
    files.each do |file|
      next unless File.exist?(file)

      File.open('file', 'r') do |file|
        file.each_line do |line|
          # line = File.readlines(file).each do |line|
          if /^[0-9]*\.[0-9]*\.[0-9]*\.[0-9]*/.match?(line)
            if line.include?("git-upload-pack") && line.include?('" 200')
              git_pull_nginx << line

            elsif line.include?("git-receive-pack") && line.include?('" 200')
              git_push_nginx << line

            elsif line.include?("api")
              api_calls_nginx  << line

            else
              web_calls_nginx  << line
            end
          else
            begin
              line = Gitlab::Json.parse(line)
              if line["env"]["OriginalCommand"].include?("git-upload-pack")
                git_pull_shell << line

              elsif line["env"]["OriginalCommand"].include?("git-receive-pack")
                git_push_shell << line
              end
            rescue JSON::ParserError, TypeError, NoMethodError
            end
          end
        end
      end
    end
    puts "API: #{calculate_rps(api_calls_nginx)}, WEB: #{calculate_rps(web_calls_nginx)}, GIT (Pull): #{calculate_rps(
      git_pull_nginx, git_pull_shell)}, Git (Push): #{calculate_rps(git_push_nginx, git_push_shell)}"
  end
end
