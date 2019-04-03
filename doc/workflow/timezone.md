# Changing your time zone

The global time zone configuration parameter can be changed in `config/gitlab.yml`:

```
# time_zone: 'UTC'
```

Uncomment and customize if you want to change the default time zone of the GitLab application.


## Viewing available timezones

To see all available time zones, run `bundle exec rake time:zones:all`.

For Omnibus installations, run `gitlab-rake time:zones:all`.

NOTE: **Note:**
Currently, this rake task does not list timezones in TZInfo format required by GitLab Omnibus during a reconfigure: [#58672](https://gitlab.com/gitlab-org/gitlab-ce/issues/58672).

## Changing time zone in omnibus installations

GitLab defaults its time zone to UTC. It has a global timezone configuration parameter in `/etc/gitlab/gitlab.rb`.

To obtain a list of timezones, you can login to your GitLab application server and run: `sudo timedatectl list-timezones`. This command will provide a list of timezones available on your server.

To update, add the time zone that best applies to your location. Here's an example:

```
gitlab_rails['time_zone'] = 'America/New_York'
```

---
After you added the configuration parameter, reconfigure and restart your GitLab instance:

```
gitlab-ctl reconfigure
gitlab-ctl restart
```

