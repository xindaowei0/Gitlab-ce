# frozen_string_literal: true

module DiffViewer
  class SVG < Base
    include Rich
    include ClientSide

    self.partial_name = 'image'
    self.extensions = %w[svg]
    self.binary = false
    self.switcher_icon = 'doc-image'

    def self.switcher_title
      _('image diff')
    end

    def self.can_render?(diff_file, verify_binary: true)
      return false unless Feature.enabled?(:diff_svg_files, diff_file.repository.project)

      super
    end
  end
end
