# frozen_string_literal: true

# See https://gitlab.com/gitlab-org/gitlab/-/issues/439590
#
# Pathname.join has a non-intuitive behavior when one of the paths starts with a /.
# This monkey-patches Pathname.join so that it logs when that behavior is triggered.
# After observing data in production we will block this behavior if possible.
#
# ```
# irb(main):005:0> Pathname.new('/tmp').join('foo', '/etc/passwd').to_s
# => "/etc/passwd"
# irb(main):006:0> File.join('/tmp', 'foo', '/etc/passwd')
# => "/tmp/foo/etc/passwd"
# ```
#
# This behavior is documented and intended but we want to patch it out because it's risky.

if Pathname.new('/tmp').join('foo', '/etc/passwd').to_s != '/etc/passwd'
  raise ScriptError, "Pathname behavior changed and the security patch might not be needed anymore"
end

module PathnamePatch
  PATHNAME_PATCH_LOGGER_MESSAGE = 'Call to Pathname.join contained an argument that started with /'

  def join(*paths)
    joined_path = super(*paths)

    if paths.any? { |path| path.is_a?(String) && path.start_with?('/') }
      Gitlab::AppLogger.warn(
        class_name: self.class.name, message: PATHNAME_PATCH_LOGGER_MESSAGE, arguments: paths, result: joined_path
      )
    end

    joined_path
  end
end

class Pathname
  prepend PathnamePatch
end
