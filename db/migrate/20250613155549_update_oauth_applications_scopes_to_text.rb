# frozen_string_literal: true

class UpdateOauthApplicationsScopesToText < Gitlab::Database::Migration[2.3]
  milestone '18.2'

  def up
    change_column :oauth_applications, :scopes, :text, default: '', null: false
  end

  def down
    change_column :oauth_applications, :scopes, :string, limit: 255, default: '', null: false
  end
end
