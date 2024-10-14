# frozen_string_literal: true

namespace :gitlab do
  namespace :db do
    desc "GitLab | DB | squash | squash as of a version"
    task :squash, [:version] => :environment do |_t, args|
      require 'git'
      git = ::Git.open(Dir.pwd)

      squasher = Gitlab::Database::Migrations::Squasher.new(
        `git ls-tree --name-only -r #{args[:version]} -- db/migrate db/post_migrate`
      )

      # Delete relevant migrations and specs
      files_to_delete = squasher.files_to_delete.filter { |f| File.exist?(f) }
      puts "\tDeleting #{files_to_delete.length} files."
      git.remove files_to_delete unless files_to_delete.empty?

      # Update db/init_structure.sql
      new_init_structure_sql = git.show(args[:version], 'db/structure.sql')
      new_init_structure_sql.gsub!(/^[^\n]+schema_migrations[^;]+;\n\n/m, '')
      new_init_structure_sql.gsub!(/^[^\n]+ar_internal_metadata[^;]+;\n\n/m, '')

      puts "\tOverwriting init_structure.sql..."
      File.write('db/init_structure.sql', new_init_structure_sql)
      git.add('db/init_structure.sql')

      # Update .rubocop_todo/
      deleted_files = `git diff --diff-filter=D --staged --name-only`.split("\n")
      puts "\tUpdating .rubocop_todo/..."
      git.add(Dir['.rubocop_todo/**/*.yml'].each do |todo_file|
        new_content = File.read(todo_file).split("\n").reject do |line|
          deleted_files.any? do |path|
            line.include?("'#{path}'")
          end
        end.join("\n")
        File.write(todo_file, "#{new_content}\n")
      end)

      # Get latest schema version
      latest_schema_version = Dir['db/migrate/*'][1].match(/\d+/)[0].to_i

      # Update db:rollback job
      puts "\tUpdating .gitlab/ci/database.gitlab-ci.yml..."
      content = File.read('.gitlab/ci/database.gitlab-ci.yml')
      content.sub!(
        /VERSION=\d+(\s*#.+)?/,
        "VERSION=#{latest_schema_version} # First #{args[:version].split('/')[0]} migration"
      )
      File.write('.gitlab/ci/database.gitlab-ci.yml', content)

      # Update `schema` in specs
      puts "\tUpdating migration schema versions..."
      git.add(Dir['spec/migration/**/*_spec.rb', 'spec/**/background_migration/**/*_spec.rb'].each do |path|
        content = File.read(path)
        match = content.match(/schema: (\d+)/)
        next unless match

        schema_version = match[1].to_i
        if schema_version < latest_schema_version
          puts "\ #{path}..."
          File.write(path, content.sub(/schema: (\d+)/, "schema: #{latest_schema_version}"))
        end
      end)

      puts "\tDone!".white
    end
  end
end
