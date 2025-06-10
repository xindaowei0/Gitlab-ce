# frozen_string_literal: true

RSpec::Matchers.define :gitaly_request_with_path do |storage_name, relative_path|
  match do |actual|
    repository = actual.repository

    repository.storage_name == storage_name &&
      repository.relative_path == relative_path
  end
end

RSpec::Matchers.define :gitaly_request_with_params do |params|
  match do |actual|
    params.reduce(true) do |r, (key, val)|
      if actual.is_a?(Array)
        actual.all? { |a| r && a[key.to_s] == val }
      else
        r && actual[key.to_s] == val
      end
    end
  end
end
