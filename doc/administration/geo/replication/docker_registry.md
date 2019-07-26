# Docker Registry for a secondary node **(PREMIUM ONLY)**

You can set up a [Docker Registry] on your
**secondary** Geo node that mirrors the one on the **primary** Geo node.

## Storage support

Docker Registry currently supports a few types of storages. If you choose a
distributed storage (`azure`, `gcs`, `s3`, `swift`, or `oss`) for your Docker
Registry on the **primary** node, you can use the same storage for a **secondary**
Docker Registry as well. For more information, read the
[Load balancing considerations][registry-load-balancing]
when deploying the Registry, and how to set up the storage driver for GitLab's
integrated [Container Registry][registry-storage].

## Replication of Docker Registry by GitLab Geo

You can enable the replication when configure your secondary node and GitLab Geo
will take care of the rest. This approach is storage-agnostic and can be used for cloud or
local storages. Whenever new image is pushed to the primary node, each secondary will pull
it to its own container repository.

### Preparing a primary node

Make sure that you have Container Registry set up and working.
We need to make Docker Registry to send notification events to the GitLab application.

Edit `/etc/gitlab/gitlab.rb` and add the following in the registry section:

```
registry['notifications'] = [
  {
    'name' => 'geo_event',
    'url' => 'https://example.com/api/v4/container_registry_event/events',
    'timeout' => '500ms',
    'threshold' => 5,
    'backoff' => '1s',
    'headers' => {
      'Authorization' => ['SECRET PHRASE']
    }
  }
]

```

Save the file and reconfigure GitLab:

```sh
gitlab-ctl reconfigure
```

That's all we need for the primary node.

### Preparing a secondary node

This has to be done on each secondary node where you're expect to see images replicated.
First of all, make sure that Docker Registry on this node is set up and working.

1. We need to copy secret registry key from primary node to secondary. It's located in
   `/var/opt/gitlab/gitlab-rails/etc/gitlab-registry.key`. This certificate keypair is required for GitLab and the Container Registry to communicate securely. As we need to allow secondary node to communicate with primary's Registry, we need to have a single keypair for all the nodes. The secondary will use this key to generate pull-only-capable,  short living JWT token to access primary's Registry.

1. Edit `/etc/gitlab/gitlab.rb` and add the following near to registry section:

   ```ruby
   gitlab_rails['primary_registry'] = {
     replication_enabled: true,
     api_url: 'http://primary.example.com:5000/' # internal address to the primary registry, will be used by GitLab to directly communicate with primary registry API
   }
   ```

1. Save the file and reconfigure GitLab:

   ```sh
   gitlab-ctl reconfigure
   ```


[ee]: https://about.gitlab.com/pricing/
[Docker Registry]: https://docs.docker.com/registry/
[registry-storage]: ../../container_registry.md#container-registry-storage-driver
[registry-load-balancing]: https://docs.docker.com/registry/deploying/#load-balancing-considerations
