# frozen_string_literal: true

module ActiveContext
  class Reference
    extend Concerns::ReferenceUtils

    DELIMITER = '|'

    def self.deserialize(string)
      ref_klass = ref_klass(string)

      if ref_klass
        ref_klass.instantiate(string)
      else
        Search::Elastic::Reference.deserialize(string)
      end
    end

    def klass
      self.class.name.demodulize
    end
  end
end
