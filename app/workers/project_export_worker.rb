# frozen_string_literal: true

class ProjectExportWorker
  include ApplicationWorker
  include ExceptionBacktrace

  sidekiq_options retry: 3

  def preload
    preload = <<EOF
    labkit/correlation.rb
    labkit/correlation/correlation_id.rb
    active_record/statement_cache.rb
    acts_as_taggable_on/tag.rb
    active_record/associations/join_dependency/join_base.rb
    active_record/associations/join_dependency/join_part.rb
    fog/storage/google.rb
    fog/storage/google_json.rb
    fog/storage/google_json/models/directory.rb
    fog/storage/google_json/models/file.rb
    fog/storage/google_json/models/directories.rb
    fog/storage/google_json/models/files.rb
    fog/storage/google_json/requests/copy_object.rb
    fog/storage/google_json/real.rb
    fog/storage/google_json/utils.rb
    fog/google/shared.rb
    fog/storage/google_json/mock.rb
    fog/storage/google_json/requests/delete_bucket.rb
    fog/storage/google_json/requests/delete_object.rb
    fog/storage/google_json/requests/delete_object_url.rb
    fog/storage/google_json/requests/get_bucket.rb
    fog/storage/google_json/requests/get_bucket_acl.rb
    fog/storage/google_json/requests/get_object.rb
    fog/storage/google_json/requests/get_object_acl.rb
    fog/storage/google_json/requests/get_object_http_url.rb
    fog/storage/google_json/requests/get_object_https_url.rb
    fog/storage/google_json/requests/get_object_metadata.rb
    fog/storage/google_json/requests/get_object_url.rb
    fog/storage/google_json/requests/list_buckets.rb
    fog/storage/google_json/requests/list_bucket_acl.rb
    fog/storage/google_json/requests/list_objects.rb
    fog/storage/google_json/requests/list_object_acl.rb
    fog/storage/google_json/requests/put_bucket.rb
    fog/storage/google_json/requests/put_bucket_acl.rb
    fog/storage/google_json/requests/put_object.rb
    fog/storage/google_json/requests/put_object_acl.rb
    fog/storage/google_json/requests/put_object_url.rb
    fog/google/monitoring.rb
    fog/compute/google.rb
    fog/dns/google.rb
    fog/google/pubsub.rb
    fog/google/sql.rb
    multi_json/adapters/json_gem.rb
    multi_json/adapters/json_common.rb
    multi_json/adapter.rb
    active_record/associations/join_dependency/join_association.rb
    fog/aws/storage.rb
    fog/aws/credential_fetcher.rb
    fog/aws/models/storage/directory.rb
    fog/aws/models/storage/files.rb
    fog/aws/models/storage/file.rb
    fog/aws/models/storage/versions.rb
    fog/aws/models/storage/version.rb
    fog/aws/models/storage/directories.rb
    fog/aws/requests/storage/abort_multipart_upload.rb
    fog/aws/requests/storage/shared_mock_methods.rb
    fog/aws/requests/storage/complete_multipart_upload.rb
    fog/aws/parsers/storage/complete_multipart_upload.rb
    fog/parsers/base.rb
    fog/aws/requests/storage/copy_object.rb
    fog/aws/parsers/storage/copy_object.rb
    fog/aws/requests/storage/delete_bucket.rb
    fog/aws/requests/storage/delete_bucket_cors.rb
    fog/aws/requests/storage/delete_bucket_lifecycle.rb
    fog/aws/requests/storage/delete_bucket_policy.rb
    fog/aws/requests/storage/delete_bucket_website.rb
    fog/aws/requests/storage/delete_object.rb
    fog/aws/requests/storage/delete_object_url.rb
    fog/aws/requests/storage/delete_multiple_objects.rb
    fog/aws/parsers/storage/delete_multiple_objects.rb
    fog/aws/requests/storage/delete_bucket_tagging.rb
    fog/aws/requests/storage/get_bucket.rb
    fog/aws/parsers/storage/get_bucket.rb
    fog/aws/requests/storage/get_bucket_acl.rb
    fog/aws/parsers/storage/access_control_list.rb
    fog/aws/requests/storage/acl_utils.rb
    fog/aws/requests/storage/get_bucket_cors.rb
    fog/aws/parsers/storage/cors_configuration.rb
    fog/aws/requests/storage/cors_utils.rb
    fog/aws/requests/storage/get_bucket_lifecycle.rb
    fog/aws/parsers/storage/get_bucket_lifecycle.rb
    fog/aws/requests/storage/get_bucket_location.rb
    fog/aws/parsers/storage/get_bucket_location.rb
    fog/aws/requests/storage/get_bucket_logging.rb
    fog/aws/parsers/storage/get_bucket_logging.rb
    fog/aws/requests/storage/get_bucket_object_versions.rb
    fog/aws/parsers/storage/get_bucket_object_versions.rb
    fog/aws/requests/storage/get_bucket_policy.rb
    fog/aws/requests/storage/get_bucket_tagging.rb
    fog/aws/parsers/storage/get_bucket_tagging.rb
    fog/aws/requests/storage/get_bucket_versioning.rb
    fog/aws/parsers/storage/get_bucket_versioning.rb
    fog/aws/requests/storage/get_bucket_website.rb
    fog/aws/parsers/storage/get_bucket_website.rb
    fog/aws/requests/storage/get_bucket_notification.rb
    fog/aws/parsers/storage/get_bucket_notification.rb
    fog/aws/requests/storage/get_object.rb
    fog/aws/requests/storage/get_object_acl.rb
    fog/aws/requests/storage/get_object_torrent.rb
    fog/aws/requests/storage/get_object_http_url.rb
    fog/aws/requests/storage/get_object_https_url.rb
    fog/aws/requests/storage/get_object_url.rb
    fog/aws/requests/storage/get_request_payment.rb
    fog/aws/parsers/storage/get_request_payment.rb
    fog/aws/requests/storage/get_service.rb
    fog/aws/parsers/storage/get_service.rb
    fog/aws/requests/storage/head_bucket.rb
    fog/aws/requests/storage/head_object.rb
    fog/aws/requests/storage/head_object_url.rb
    fog/aws/requests/storage/initiate_multipart_upload.rb
    fog/aws/parsers/storage/initiate_multipart_upload.rb
    fog/aws/requests/storage/list_multipart_uploads.rb
    fog/aws/parsers/storage/list_multipart_uploads.rb
    fog/aws/requests/storage/list_parts.rb
    fog/aws/parsers/storage/list_parts.rb
    fog/aws/requests/storage/post_object_hidden_fields.rb
    fog/aws/requests/storage/post_object_restore.rb
    fog/aws/requests/storage/put_bucket.rb
    fog/aws/requests/storage/put_bucket_acl.rb
    fog/aws/requests/storage/put_bucket_cors.rb
    fog/aws/requests/storage/put_bucket_lifecycle.rb
    fog/aws/requests/storage/put_bucket_logging.rb
    fog/aws/requests/storage/put_bucket_policy.rb
    fog/aws/requests/storage/put_bucket_tagging.rb
    fog/aws/requests/storage/put_bucket_versioning.rb
    fog/aws/requests/storage/put_bucket_website.rb
    fog/aws/requests/storage/put_bucket_notification.rb
    fog/aws/requests/storage/put_object.rb
    fog/aws/requests/storage/put_object_acl.rb
    fog/aws/requests/storage/put_object_url.rb
    fog/aws/requests/storage/put_request_payment.rb
    fog/aws/requests/storage/sync_clock.rb
    fog/aws/requests/storage/upload_part.rb
    fog/aws/signaturev4.rb
    fog/xml/connection.rb
    fog/xml/sax_parser_connection.rb
    temple/generators/rails_output_buffer.rb
    temple/generators/string_buffer.rb
    temple/static_analyzer.rb
    premailer/adapter/nokogiri.rb
    google/apis/monitoring_v3.rb
    google/apis/monitoring_v3/service.rb
    google/apis/monitoring_v3/classes.rb
    google/apis/monitoring_v3/representations.rb
    google/apis/dns_v1.rb
    google/apis/dns_v1/service.rb
    google/apis/dns_v1/classes.rb
    google/apis/dns_v1/representations.rb
    google/apis/pubsub_v1.rb
    google/apis/pubsub_v1/service.rb
    google/apis/pubsub_v1/classes.rb
    google/apis/pubsub_v1/representations.rb
    google/apis/sqladmin_v1beta4.rb
    google/apis/sqladmin_v1beta4/service.rb
    google/apis/sqladmin_v1beta4/classes.rb
    google/apis/sqladmin_v1beta4/representations.rb
    google/apis/storage_v1.rb
    google/apis/storage_v1/service.rb
    google/apis/storage_v1/classes.rb
    google/apis/storage_v1/representations.rb
EOF
    
    preload.lines.each do |line|
      require line
    end
  end

  def perform(current_user_id, project_id, after_export_strategy = {}, params = {})
    #preload

    with_reports do
      current_user = User.find(current_user_id)
      project = Project.find(project_id)
      after_export = build!(after_export_strategy)

      ::Projects::ImportExport::ExportService.new(project, current_user, params).execute(after_export)

      nil
    end
  end

  def force_gc
    10.times { GC.start }
  end

  def with_reports
    ObjectSpace::trace_object_allocations_start

    force_gc

    File.open("report_before.json", "w") { |f| ObjectSpace.dump_all(output: f) }
    yield
  ensure
    force_gc
    File.open("report_after.json", "w") { |f| ObjectSpace.dump_all(output: f) }
  end

  private

  def build!(after_export_strategy)
    strategy_klass = after_export_strategy&.delete('klass')

    Gitlab::ImportExport::AfterExportStrategyBuilder.build!(strategy_klass, after_export_strategy)
  end
end
