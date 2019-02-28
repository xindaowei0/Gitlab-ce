# frozen_string_literal: true

class Tree
  include Gitlab::MarkupHelper
  include Gitlab::Utils::StrongMemoize

  attr_accessor :repository, :sha, :path, :entries

  def initialize(repository, sha, path = "/", recursive: false)
    path = "/" if path.blank?

    @repository = repository
    @sha = sha
    @path = path

    git_repo = @repository.raw_repository
    @entries = Gitlab::Git::Tree.where(git_repo, @sha, @path, recursive)
  end

  def readme_path
    strong_memoize(:readme_path) do
      available_readmes = blobs.select { |blob|
        Gitlab::FileDetector.type_of(blob.name) == :readme
      }

      previewable_readmes = available_readmes.select { |blob|
        previewable?(blob.name)
      }

      plain_readmes = available_readmes.select { |blob|
        plain?(blob.name)
      }

      # Prioritize previewable over plain readmes
      entry = previewable_readmes.first || plain_readmes.first
      next nil unless entry

      if path == "/"
        entry.name
      else
        File.join(path, entry.name)
      end
    end
  end

  def readme
    strong_memoize(:readme) do
      repository.blob_at(sha, readme_path) if readme_path
    end
  end

  def trees
    @entries.select(&:dir?)
  end

  def blobs
    @entries.select(&:file?)
  end

  def submodules
    @entries.select(&:submodule?)
  end

  def sorted_entries
    trees + blobs + submodules
  end
end
