# frozen_string_literal: true

module WorkItems
  module Widgets
    module CrmContactsService
      class UpdateService < BaseService
        def before_update_in_transaction(params:)
          raw_contact_ids = params[:contact_ids]
          service_response!(error(missing_contact_ids_array_message)) unless raw_contact_ids.is_a?(Array)

          project = work_item.project
          service_response!(error(unsupported_work_item_message)) if project.nil?
          service_response!(error(feature_disabled_message)) unless feature_enabled?(project)

          contact_ids = raw_contact_ids.compact.map do |contact_id|
            unless contact_id.respond_to?(:model_id)
              raise Gitlab::Graphql::Errors::ArgumentError, "Contact #{contact_id} is invalid."
            end

            contact_id.model_id.to_i
          end

          attribute_name = case params[:operation_mode]
                           when Types::MutationOperationModeEnum.enum[:append]
                             :add_ids
                           when Types::MutationOperationModeEnum.enum[:remove]
                             :remove_ids
                           else
                             :replace_ids
                           end

          ::Issues::SetCrmContactsService.new(
            project: project,
            current_user: current_user,
            params: { attribute_name => contact_ids }
          ).execute(work_item)
        end

        private

        def feature_enabled?(project)
          project.group&.crm_enabled?
        end

        def feature_disabled_message
          _('Feature disabled')
        end

        def missing_contact_ids_array_message
          _('contact_ids parameter missing or not an array')
        end

        def unsupported_work_item_message
          _('Work item not supported')
        end
      end
    end
  end
end
