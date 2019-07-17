---
type: reference, howto
---

# Rate limits

NOTE: **Note:**
You may also be interested in
[GitLab.com-specific rate limits](../user/gitlab_com/index.md#gitlabcom-specific-rate-limits).

## Admin Area settings

See
[User and IP rate limits](../user/admin_area/settings/user_and_ip_rate_limits.md).

## Rack Attack initializer

This method of rate limiting is cumbersome, but has some advantages. It allows
throttling of specific paths, and is also integrated into Git and container
registry requests. See [Rack Attack initializer](rack_attack.md).
