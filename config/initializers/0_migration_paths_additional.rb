# frozen_string_literal: true

# Because we use Gitlab::Database, which in turn uses prepend_mod_with,
# we need this intializer to be after config/initializers/0_inject_enterprise_edition_module.rb.

# Post deployment migrations are included by default. This file must be loaded
# before other initializers as Rails may otherwise memoize a list of migrations
# excluding the post deployment migrations.

# During the split of load balancing to a gem, we've already loaded Gitlab::Database::LoadBalancing before this line runs
# As a result, we don't trigger an auto-load of Gitlab::Database from lib/gitlab/database.rb .
# Force load that file to fix this temporarily
# TODO: fix this before merge
# TODO: understand why this isn't a problem for calls like `Gitlab.com?` too
require Rails.root.join('lib/gitlab/database.rb')

Gitlab::Database.add_post_migrate_path_to_rails
