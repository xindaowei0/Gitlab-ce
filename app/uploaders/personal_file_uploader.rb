# frozen_string_literal: true

class PersonalFileUploader < FileUploader
  # Re-Override
  def self.root
    options.storage_path
  end

  def self.base_dir(model, _store = nil)
    # base_dir is the path seen by the user when rendering Markdown, so
    # it should be the same for both local and object storage. It is
    # typically prefaced with /uploads/-/system, but that prefix
    # is omitted in the path stored on disk.
    File.join(options.base_dir, model_path_segment(model))
  end

  def self.model_path_segment(model)
    return 'temp/' unless model

    File.join(model.class.to_s.underscore, model.id.to_s)
  end

  def object_store
    return Store::LOCAL unless model

    super
  end

  # model_path_segment does not require a model to be passed, so we can always
  # generate a path, even when there's no model.
  def model_valid?
    true
  end

  # Revert-Override
  def store_dir
    store_dirs[object_store]
  end

  def upload_paths(identifier)
    [
      File.join(secret, identifier),
      File.join(self.class.model_path_segment(model), secret, identifier)
    ]
  end

  def store_dirs
    {
      Store::LOCAL => File.join(base_dir, dynamic_segment),
      Store::REMOTE => File.join(self.class.model_path_segment(model), dynamic_segment)
    }
  end

  private

  def secure_url
    File.join('/', base_dir, secret, file.filename)
  end
end
