# frozen_string_literal: true

class RemoveCiRunnersIpAddressColumn < Gitlab::Database::Migration[2.2]
  milestone '17.1'

  def up
    remove_column :ci_runners, :ip_address
  end

  def down
    add_column :ci_runners, :ip_address, :string
  end
end
