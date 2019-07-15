# frozen_string_literal: true

class SubmoduleLinks
  include Gitlab::Utils::StrongMemoize

  def initialize(repository)
    @repository = repository
  end

  def for(blob, sha)
    submodule_url = submodule_url_for(sha)[blob.path]
    SubmoduleHelper.submodule_links_for_url(blob.id, submodule_url, @repository)
  end

  private

  def submodule_url_for(sha)
    strong_memoize(:"submodule_links_for_#{sha}") do
      @repository.submodule_urls_for(sha)
    end
  end
end
