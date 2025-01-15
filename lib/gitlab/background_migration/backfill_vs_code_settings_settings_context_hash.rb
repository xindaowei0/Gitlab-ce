# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillVsCodeSettingsSettingsContextHash < BatchedMigrationJob
      operation_name :backfill_vs_code_settings_settings_context_hash
      scope_to ->(relation) { relation.where(setting_type: "extensions").where(settings_context_hash: nil) }
      feature_category :web_ide

      def perform
        # This is a hash of the following value: "web_ide_#{service_url}_#{item_url}_#{resource_template_url}"
        # service_url: https://open-vsx.org/vscode/gallery
        # item_url: https://open-vsx.org/vscode/item
        # resource_template_url: https://open-vsx.org/vscode/asset/{publisher}/{name}/{version}/Microsoft.VisualStudio.Code.WebResources/{path}
        new_settings_context_hash = '2e0d3e8c1107f9ccc5ea'

        each_sub_batch do |sub_batch|
          vs_code_settings = sub_batch.map do |vs_code_setting|
            vs_code_setting.attributes.merge(settings_context_hash: new_settings_context_hash)
          end

          VsCode::Settings::VsCodeSetting.upsert_all(vs_code_settings)
        end
      end
    end
  end
end
