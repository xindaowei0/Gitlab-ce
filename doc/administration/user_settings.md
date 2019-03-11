# Modifying global user settings

## Disallow users creating top-level groups

By default, new users can create top-level groups. To disable this, modify the appropriate configuration file.

For Omnibus installations, add the following to `/etc/gitlab/gitlab.rb`:

In `/etc/gitlab/gitlab.rb`:

```ruby
gitlab_rails['gitlab_default_can_create_group'] = false
```

For source installations, uncomment the following line in `config/gitlab.yml`:

In `config/gitlab.yml`, uncomment the following line:

```yaml
# default_can_create_group: false  # default: true
```

### Don't allow username changes

By default, new users are able to change their usernames. To disable this:

#### Configuration for Omnibus installations

In `/etc/gitlab/gitlab.rb`:

```ruby
gitlab_rails['gitlab_username_changing_enabled'] = false
```

#### Configuration for installations from source

In `config/gitlab.yml`, uncomment the following line:

```yaml
# username_changing_enabled: false # default: true - User can change her username/namespace
```