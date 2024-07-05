# frozen_string_literal: true

module PersonalAccessTokens
  class CreateService < BaseService
    def initialize(current_user:, target_user:, params: {}, concatenate_errors: true)
      @current_user = current_user
      @target_user = target_user
      @params = params.dup
      @ip_address = @params.delete(:ip_address)
      @concatenate_errors = concatenate_errors
    end

    def execute
      return ServiceResponse.error(message: 'Not permitted to create') unless creation_permitted?

      token = nil
      errors = []

      ApplicationRecord.transaction do
        token = target_user.personal_access_tokens.create!(personal_access_token_params)
        if params[:personal_access_token_advanced_scopes].present?
          begin
            create_advanced_scopes(token, params[:personal_access_token_advanced_scopes])
          rescue ActiveRecord::RecordInvalid => e
            errors.concat(e.record.errors.full_messages)
            raise ActiveRecord::Rollback
          end
        end
      end

      if token&.persisted?
        log_event(token)
        notification_service.access_token_created(target_user, token.name)
        ServiceResponse.success(payload: { personal_access_token: token })
      else
        message = errors.present? ? errors.to_sentence : token.errors.full_messages.to_sentence
        ServiceResponse.error(message: message, payload: { personal_access_token: token })
      end
    end

    private

    attr_reader :target_user, :ip_address

    def personal_access_token_params
      {
        name: params[:name],
        impersonation: params[:impersonation] || false,
        scopes: params[:scopes],
        expires_at: pat_expiration
      }
    end

    def create_advanced_scopes(token, advanced_scopes_params)
      unless advanced_scopes_params.each_line.count <= Authz::PersonalAccessTokenAdvancedScopes::ADVANCED_SCOPES_MAX_LINES
        return
      end

      advanced_scopes_params.each_line do |scope|
        scope = scope.split
        methods = scope[0].split(',')
        path_regex = scope[1]
        token.personal_access_token_advanced_scopes.create!(methods: methods, path_regex: path_regex)
      end
    end

    def pat_expiration
      params[:expires_at].presence || max_expiry_date
    end

    def max_expiry_date
      PersonalAccessToken::MAX_PERSONAL_ACCESS_TOKEN_LIFETIME_IN_DAYS.days.from_now
    end

    def creation_permitted?
      Ability.allowed?(current_user, :create_user_personal_access_token, target_user)
    end

    def log_event(token)
      log_info("PAT CREATION: created_by: '#{current_user.username}', created_for: '#{token.user.username}', token_id: '#{token.id}'")
    end
  end
end

PersonalAccessTokens::CreateService.prepend_mod_with('PersonalAccessTokens::CreateService')
