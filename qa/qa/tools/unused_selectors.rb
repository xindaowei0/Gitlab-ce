# frozen_string_literal: true

require 'fileutils'
require 'progressbar'

module QA
  module Tools
    class UnusedSelectors
      def self.find(codebase_paths, qa_directory_path, specs_paths, write_file)
        progressbar = ProgressBar.create
        selectors = find_selectors(codebase_paths, progressbar, write_file)
        unused_selectors = find_unused_selectors(selectors, qa_directory_path, specs_paths, progressbar)

        output_unused_selectors(unused_selectors)

        write_unused_selectors_to_file(unused_selectors) if write_file

        return if ENV.fetch('UNUSED_SELECTOR_EXIT_CODE', 'true').eql?('false')

        exit(unused_selectors.empty? ? 0 : 1)
      end

      def self.write_unused_selectors_to_file(unused_selectors)
        current_dir = File.dirname(__FILE__)
        relative_path = File.join(current_dir, 'unused_selector_todo.txt')

        File.open(relative_path, 'w') do |file|
          unused_selectors.each do |selector, filepaths|
            file.write("#{selector},#{filepaths.join(',')}\n")
          end
        end
      end

      def self.output_unused_selectors(selectors)
        selectors.each do |selector, files|
          puts '----------------------------------------------------------------'
          puts "Found unused selector - #{selector}"
          puts "found in file(s) - #{files.join(', ')}"
        end
      end

      def self.read_todo_file(todo_file_path)
        todo_selectors = {}
        return todo_selectors unless File.exist?(todo_file_path)

        File.foreach(todo_file_path) do |line|
          selector, file_paths = line.strip.split(',', 2)
          todo_selectors[selector] = file_paths.split(',')
        end

        todo_selectors
      end

      def self.find_selectors(codebase_paths, progressbar, write_file)
        if !write_file
          current_dir = File.dirname(__FILE__)
          relative_path = File.join(current_dir, 'unused_selector_todo.txt')
          todo_selectors = read_todo_file(relative_path)
        else
          todo_selectors = {}
        end

        overall_selectors = {}
        codebase_paths.each do |codebase_path|
          vue_haml_files = Dir.glob(["#{codebase_path}/**/*.{vue,haml}"])
          overall_selectors.merge!(extract_selectors_from_files(vue_haml_files, todo_selectors))
        end
        progressbar.progress = 0.5
        overall_selectors
      end

      def self.extract_selectors_from_files(files, todo_selectors)
        root_path = File.expand_path('../../..', __dir__)

        selectors = {}

        files.each do |file|
          relative_path = Pathname.new(file).relative_path_from(Pathname.new(root_path))

          next if todo_selectors.values.flatten.include?(relative_path)

          contents = File.read(file)
          extracted_selectors = contents.scan(/.*(?:data-testid="|testid: ')(.*?)(?:'|").*/).flatten
          extracted_selectors.each do |selector|
            next if todo_selectors.key?(selector)

            selectors[selector] = [] if selectors[selector].nil?
            selectors[selector] << relative_path.to_s
          end
        end
        selectors
      end

      def self.find_unused_selectors(selectors, qa_directory_path, specs_paths, progressbar)
        unused_selectors = selectors.dup

        qa_files = Dir.glob("#{qa_directory_path}/**/*.rb", File::FNM_CASEFOLD)
        qa_files.each do |qa_file|
          qa_file_contents = File.read(qa_file)
          selectors.each_key do |selector|
            unused_selectors.delete(selector) if qa_file_contents.include?("element '#{selector}'")
          end
          progressbar.progress = 0.75
        end

        specs_paths.each do |spec_path|
          specs = Dir.glob(["#{spec_path}/**/*_spec.*", "#{spec_path}/**/*_examples.*"])

          specs.each do |spec|
            spec_contents = File.read(spec)
            selectors.each_key do |selector|
              unused_selectors.delete(selector) if spec_contents.include?(selector)
            end
          end
        end
        progressbar.progress = 1.0

        unused_selectors
      end

      def run(write_file)
        current_dir = File.dirname(__FILE__)
        app_dir = File.join(current_dir, '../../..', 'app')
        ee_app_dir = File.join(current_dir, '../../..', 'ee', 'app')
        spec_dir = File.join(current_dir, '../../..', 'spec')
        ee_spec_dir = File.join(current_dir, '../../..', 'ee', 'spec')
        qa_dir = File.join(current_dir, '../..')
        UnusedSelectors.find([app_dir, ee_app_dir], qa_dir, [spec_dir, ee_spec_dir], write_file)
      end
    end
  end
end
