module CyclonedxProto
  module_function def version
    File.open(File.join(File.dirname(__FILE__), '../../VERSION')).read
  end
end
