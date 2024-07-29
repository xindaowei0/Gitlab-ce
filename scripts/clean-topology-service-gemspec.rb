#!/usr/bin/env ruby
# frozen_string_literal: true

filepath = ARGV[0]
content = File.read(filepath)

old_spec_files = <<-TEXT
  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  spec.files = Dir.chdir(__dir__) do
    `git ls-files -z`.split("\\x0").reject do |f|
      (f == __FILE__) || f.match(%r{\\A(?:(?:bin|test|spec|features)/|\\.(?:git|circleci)|appveyor)})
    end
  end
TEXT

new_spec_files = <<-TEXT
  spec.files = Dir['lib/**/*.rb']
TEXT

content = content.gsub(old_spec_files, new_spec_files)
File.write(filepath, content)
