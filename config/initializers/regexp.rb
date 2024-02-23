# frozen_string_literal: true

# Timeout if Regular expression takes more than one seconds to compute
Regexp.timeout = 1.0 if RUBY_VERSION > "3.2"
