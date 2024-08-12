# frozen_string_literal: true

namespace :gitlab do
  namespace :praefect do
    def int?(string)
      true if Integer(string)
    rescue StandardError
      false
    end

    def print_multiple_projects_checksums(array_of_headers, array_of_rows)
      width = 0

      array_of_rows.each_with_index do |rows, i|
        width = [rows.map(&:length).max, array_of_headers[i].map(&:length).max, width].max
        rows.each_with_index do |val, j|
          array_of_headers[i][j] = array_of_headers[i][j].ljust(width)
          array_of_rows[i][j] = array_of_rows[i][j].ljust(width)
        end
        array_of_rows[i] = array_of_rows[i].join(' | ')
      end

      header_str = array_of_headers.to_set.join(' | ')
      puts header_str
      puts '-' * header_str.length
      puts array_of_rows
      puts '-' * header_str.length
    end

    def print_single_project_checksums(header, row)
      header.each_with_index do |val, i|
        width = [val.length, row[i].length].max
        header[i] = header[i].ljust(width)
        row[i] = row[i].ljust(width)
      end

      header_str = header.join(' | ')
      puts header_str
      puts '-' * header_str.length
      puts row.join(' | ')
      puts '-' * header_str.length
    end

    def get_replicas_checksum(project)
      replicas_resp = project.repository.replicas

      sorted_replicas = replicas_resp.replicas.sort_by { |r| r.repository.storage_name }

      header = ['Project name'] << "#{replicas_resp.primary.repository.storage_name} (primary)"
      header.concat(sorted_replicas.map { |r| r.repository.storage_name })

      row = [project.name] << replicas_resp.primary.checksum
      row.concat(sorted_replicas.map { |r| r.checksum })
      [header, row]
    end

    desc 'GitLab | Praefect | Check replicas'
    task :replicas, [:project_id] => :gitlab_environment do |t, args|
      warn_user_is_not_gitlab

      if args.project_id.present?

        unless int?(args.project_id)
          puts 'argument must be a valid project_id'
          next
        end

        project = Project.find_by_id(args.project_id)

        if project.nil?

          puts 'No project was found with that id'
          next
        end

        begin
          header, row = get_replicas_checksum(project)
        rescue StandardError
          puts 'Something went wrong when getting replicas.'
          next
        end

        puts "\n"
        print_single_project_checksums(header, row)

      else
        array_of_headers = []
        array_of_rows = []
        Project.find_each do |project|
          header, row = get_replicas_checksum(project)
          array_of_headers << header
          array_of_rows << row
        rescue StandardError
          puts 'Something went wrong when getting replicas.'
          break
        end

        puts "\n"
        print_multiple_projects_checksums(array_of_headers, array_of_rows)

      end
    end
  end
end
