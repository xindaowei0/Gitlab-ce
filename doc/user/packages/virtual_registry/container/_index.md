---
stage: Package
group: Container Registry
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
title: Container virtual registry
description: Use the container virtual registry to cache container images from upstream registries.
---

{{< details >}}

- Tier: Premium, Ultimate
- Offering: GitLab.com, GitLab Self-Managed, GitLab Dedicated
- Status: Experiment

{{< /details >}}

{{< history >}}

- [Introduced](https://gitlab.com/gitlab-org/gitlab/-/issues/548794) in GitLab 18.5 [with a flag](../../../../administration/feature_flags/_index.md) named `container_virtual_registries`. Disabled by default.

{{< /history >}}

{{< alert type="flag" >}}

The availability of this feature is controlled by a feature flag.
For more information, see the history.

{{< /alert >}}

The GitLab container virtual registry is a local proxy you can use to cache container images from
upstream registries. It acts as a pull-through cache, storing frequently-accessed images locally
to reduce bandwidth usage and improve build performance.

For information about managing virtual registries, upstreams, and cache entries, see the
[Container virtual registry API](../../../../api/container_virtual_registries.md).

## Prerequisites

Before you can use the Container virtual registry:

- Review the [prerequisites](../_index.md#prerequisites) to use the virtual registry.

When using the Container virtual registry, remember the following restrictions:

- You can create up to `5` Container virtual registries per top-level group.
- You can set only `5` upstreams to a given Container virtual registry.
- For technical reasons, the `proxy_download` setting is force enabled, no matter what the value in the [object storage configuration](../../../../administration/object_storage.md#proxy-download) is configured to.
- Geo support is not implemented.

## Authenticate with the container virtual registry

Because the container virtual registry stores Docker images in a space associated with your group,
you must authenticate with it.

To manually sign in:

```shell
echo "$CONTAINER_REGISTRY_PASSWORD" | docker login gitlab.example.com/virtual_registries/container/1 --username my_username --password-stdin
```

You can authenticate using:

- A [personal access token](../../../profile/personal_access_tokens.md).
- A [group deploy token](../../../project/deploy_tokens/_index.md) for the top-level group hosting the considered virtual registry.
- A [group access token](../../../group/settings/group_access_tokens.md) for the top-level group hosting the considered virtual registry.
- A [CI job token](../../../../ci/jobs/ci_job_token.md).

Tokens need one of the following scopes:

- `api`: Grants full API access.
- `read_virtual_registry`: Grants read-only access (pull) to container images through the virtual registry.

Access tokens and the CI job token are resolved to users. The resolved user must be either:

- A direct member of the top-level group with the minimal access level of `guest`.
- A GitLab instance administrator.
- A direct member of one of the projects included in the top-level group.

The container virtual registry follows the [Docker v2 token authentication flow](https://distribution.github.io/distribution/spec/auth/token/),
issuing the client a JWT to use for the pulls. The JWT issued as a result of authenticating
expires after some time. When the token expires, most Docker clients store your credentials and
automatically request a new token without further action.

### Authenticate within CI/CD

Runners can authenticate to the container virtual registry using the CI/CD job token.
To pull through the virtual registry in your CI/CD pipeline, use the virtual registry URL
with the predefined authentication variables.

Example pulling an image from a virtual registry:

```yaml
# .gitlab-ci.yml
image: gitlab.example.com/virtual_registries/container/1/alpine:latest

variables:
  DOCKER_HOST: tcp://docker:2375
  DOCKER_TLS_CERTDIR: ""

services:
  - docker:20.10.16-dind

build:
  image: docker:20.10.16-cli
  before_script:
    - echo "$CI_JOB_TOKEN" | docker login gitlab.example.com/virtual_registries/container/1 -u $CI_REGISTRY_USER --password-stdin
  script:
    - docker pull gitlab.example.com/virtual_registries/container/1/nginx:latest
    - docker build -t test .
```

You can also use [custom CI/CD variables](../../../../ci/variables/_index.md#for-a-project) to store and access your personal access token or deploy token.

## Pull container images from the virtual registry

To pull a container image through the virtual registry:

1. Authenticate with the virtual registry.
1. Use the virtual registry URL format when pulling images:

   ```plaintext
   <gitlab_domain>/virtual_registries/container/<registry_id>/<image_path>:<tag>
   ```

For example:

- Pull an image by tag:

  ```shell
  docker pull gitlab.example.com/virtual_registries/container/1/library/alpine:latest
  ```

- Pull an image by digest:

  ```shell
  docker pull gitlab.example.com/virtual_registries/container/1/library/alpine@sha256:c9375e662992791e3f39e919b26f510e5254b42792519c180aad254e6b38f4dc
  ```

- Use in a `Dockerfile`:

  ```dockerfile
  FROM gitlab.example.com/virtual_registries/container/1/library/alpine:latest
  ```

- Use in a `.gitlab-ci.yml` file:

  ```yaml
  image: gitlab.example.com/virtual_registries/container/1/library/alpine:latest
  ```

When you pull an image, the virtual registry:

1. Checks if the image is already cached.
1. If cached and still valid (based on the upstream's `cache_validity_hours` setting), serves the image from the cache.
1. If not cached or the cache is stale, fetches the image from the configured upstream registry and caches it.
1. Serves the image to your Docker client.

### How the virtual registry determines if a cached image is stale

If you are using an image tag like `alpine:latest`, the image changes over time. Each time it changes,
the manifest contains different information about which blobs to request. The virtual registry does not
pull a new image each time the manifest changes; it checks only when the manifest becomes stale based on
the `cache_validity_hours` setting configured for the upstream.

The virtual registry starts all requests with a HEAD request to the upstream. If the manifest
has become stale, only then is a new image pulled.

For example, if your pipeline pulls `node:latest` and the upstream has `cache_validity_hours` set to 24,
the virtual registry caches the entire image and only updates it if the cache expires or if `node:latest`
changes in the upstream registry.

## Troubleshooting

### Authentication error: `HTTP Basic: Access Denied`

If you receive an `HTTP Basic: Access denied` error when authenticating against the virtual registry,
refer to the [two-factor authentication troubleshooting guide](../../../profile/account/two_factor_authentication_troubleshooting.md).

### Virtual registry connection failure

If a service alias is not set, the `docker:20.10.16` image is unable to find the
`dind` service, and an error like the following is thrown:

```plaintext
error during connect: Get http://docker:2376/v1.39/info: dial tcp: lookup docker on 192.168.0.1:53: no such host
```

This can be resolved by setting a service alias for the Docker service:

```yaml
services:
  - name: docker:20.10.16-dind
    alias: docker
```

### Issues when authenticating to the virtual registry from CI/CD jobs

GitLab Runner authenticates automatically using the CI/CD job token. However, the underlying Docker engine
is still subject to its [authorization resolving process](https://docs.gitlab.com/runner/configuration/advanced-configuration.html#precedence-of-docker-authorization-resolving).

Misconfigurations in the authentication mechanism may cause `HTTP Basic: Access denied` and `403: Access forbidden` errors.

You can use the job logs to view the authentication mechanism used to authenticate against the virtual registry:

```plaintext
Authenticating with credentials from $DOCKER_AUTH_CONFIG
```

```plaintext
Authenticating with credentials from /root/.docker/config.json
```

```plaintext
Authenticating with credentials from job payload (GitLab Registry)
```

Make sure you are using the expected authentication mechanism.

### `Not Found` or `404` error when pulling image

Errors like these might indicate that:

- The user running the job doesn't have at least the Guest role for the group that owns the virtual registry.
- The virtual registry ID in the URL is incorrect.
- The upstream registry does not contain the requested image.
- The virtual registry has no upstreams configured.

Example error messages:

```plaintext
ERROR: gitlab.example.com/virtual_registries/container/1/library/alpine:latest: not found
```

```plaintext
ERROR: Job failed: failed to pull image "gitlab.example.com/virtual_registries/container/1/library/alpine:latest" with specified policies [always]:
Error response from daemon: error parsing HTTP 404 response body: unexpected end of JSON input: "" (manager.go:237:1s)
```

To resolve:

1. Verify you have at least the Guest role for the group.
1. Confirm the virtual registry ID is correct.
1. Check that the virtual registry has at least one upstream configured.
1. Verify the image exists in the upstream registry.
