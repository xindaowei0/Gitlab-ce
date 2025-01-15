#!/usr/bin/env ruby

# frozen_string_literal: true

require 'json'
require 'pathname'

root_dir = Pathname.new(__dir__).parent

resultsets = Dir.glob(root_dir.join('coverage', '*', '.resultset.json'))
resultsets.each do |path|
  path = Pathname.new(path)
  content = path.read
  size_before = content.length
  content = JSON.dump(JSON.parse(content))
  size_after = content.length
  File.write(path, content)

  delta = "(#{(100 * (size_after - size_before) / size_before).round}%)"
  size_before = "#{(size_before / 1024).round}KB"
  size_after = "#{(size_after / 1024).round}KB"
  puts "Minified #{path.relative_path_from(root_dir)}: #{size_before} -> #{size_after} #{delta}"
end
