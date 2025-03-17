# frozen_string_literal: true

require 'open-uri'
require 'json'

class Cloner
  REPO = 'https://github.com/CycloneDX/specification.git'

  def initialize(version)
    @version = version
  end

  def execute
    clone
    write_version
  end

  private

  def clone
    puts "Cloning specification version #{version}"

    `git clone --depth 1 --branch #{version} -- #{REPO} #{tmp}`
  end

  def write_version
    File.write(version_file, version)
  end

  def version
    @version || releases.first['tag_name']
  end

  def releases
    raw = URI.open('https://api.github.com/repos/cyclonedx/specification/releases').read
    JSON.parse(raw)
  end

  def tmp
    File.join(project_root, 'tmp/')
  end

  def version_file
    File.join(project_root, 'VERSION')
  end

  def project_root
    File.absolute_path(File.join(pwd, '../'))
  end

  def pwd
    File.dirname(__FILE__)
  end
end
