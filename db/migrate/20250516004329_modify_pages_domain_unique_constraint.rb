# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class ModifyPagesDomainUniqueConstraint < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  def up
    remove_concurrent_index_by_name :pages_domains, "index_pages_domains_on_domain_and_wildcard"

    add_concurrent_index :pages_domains, [:domain, :wildcard],
      unique: true,
      where: "verified_at IS NOT NULL",
      name: "index_verified_pages_domains_on_domain_and_wildcard"
  end

  def down
    remove_concurrent_index_by_name :pages_domains, "index_verified_pages_domains_on_domain_and_wildcard"
    add_concurrent_index :pages_domains, [:domain, :wildcard], unique: true
  end
end
