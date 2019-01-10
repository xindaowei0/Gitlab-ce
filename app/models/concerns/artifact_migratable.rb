# frozen_string_literal: true

# Adapter class to unify the interface between mounted uploaders and the
# Ci::Artifact model
# Meant to be prepended so the interface can stay the same
module ArtifactMigratable
  def artifacts_file
    file = job_artifacts_archive&.file
    file ||= legacy_artifacts_file if Feature.enabled?(:ci_enable_legacy_artifacts)
    file
  end

  def artifacts_metadata
    file = job_artifacts_metadata&.file
    file ||= legacy_artifacts_metadata if Feature.enabled?(:ci_enable_legacy_artifacts)
    file
  end

  def artifacts?
    !artifacts_expired? && artifacts_file.exists?
  end

  def artifacts_metadata?
    artifacts? && artifacts_metadata.exists?
  end

  def artifacts_file_changed?
    changed = job_artifacts_archive&.file_changed?
    changed ||= attribute_changed?(:artifacts_file) if Feature.enabled?(:ci_enable_legacy_artifacts)
    changed
  end

  def remove_artifacts_file!
    if job_artifacts_archive
      job_artifacts_archive.destroy
    elsif Feature.enabled?(:ci_enable_legacy_artifacts)
      remove_legacy_artifacts_file!
    end
  end

  def remove_artifacts_metadata!
    if job_artifacts_metadata
      job_artifacts_metadata.destroy
    elsif Feature.enabled?(:ci_enable_legacy_artifacts)
      remove_legacy_artifacts_metadata!
    end
  end

  def artifacts_size
    read_attribute(:artifacts_size).to_i + job_artifacts.sum(:size).to_i
  end
end
