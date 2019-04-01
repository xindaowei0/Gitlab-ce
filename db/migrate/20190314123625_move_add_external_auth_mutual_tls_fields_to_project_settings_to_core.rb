# frozen_string_literal: true

class MoveAddExternalAuthMutualTlsFieldsToProjectSettingsToCore < ActiveRecord::Migration[5.0]
  DOWNTIME = false

  def up
    unless column_exists?(:application_settings,
                          :external_auth_client_cert)
      add_column :application_settings,
                 :external_auth_client_cert, :text
    end

    unless column_exists?(:application_settings,
                          :encrypted_external_auth_client_key)
      add_column :application_settings,
                 :encrypted_external_auth_client_key, :text
    end

    unless column_exists?(:application_settings,
                          :encrypted_external_auth_client_key_iv)
      add_column :application_settings,
                 :encrypted_external_auth_client_key_iv, :string
    end

    unless column_exists?(:application_settings,
                          :encrypted_external_auth_client_key_pass)
      add_column :application_settings,
                 :encrypted_external_auth_client_key_pass, :string
    end

    unless column_exists?(:application_settings,
                          :encrypted_external_auth_client_key_pass_iv)
      add_column :application_settings,
                 :encrypted_external_auth_client_key_pass_iv, :string
    end
  end

  def down
    if column_exists?(:application_settings,
                      :external_auth_client_cert)
      remove_column :application_settings,
                    :external_auth_client_cert
    end

    if column_exists?(:application_settings,
                      :encrypted_external_auth_client_key)
      remove_column :application_settings,
                    :encrypted_external_auth_client_key
    end

    if column_exists?(:application_settings,
                      :encrypted_external_auth_client_key_iv)
      remove_column :application_settings,
                    :encrypted_external_auth_client_key_iv
    end

    if column_exists?(:application_settings,
                      :encrypted_external_auth_client_key_pass)
      remove_column :application_settings,
                    :encrypted_external_auth_client_key_pass
    end

    if column_exists?(:application_settings,
                      :encrypted_external_auth_client_key_pass_iv)
      remove_column :application_settings,
                    :encrypted_external_auth_client_key_pass_iv
    end
  end
end
