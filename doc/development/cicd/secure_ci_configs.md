---
stage: Verify
group: Pipeline Execution
info: Any user with at least the Maintainer role can merge updates to this content. For details, see https://docs.gitlab.com/ee/development/development_processes.html#development-guidelines-review.
---

# GitLab CI Configuration Security Guidelines

This document focuses on security best practices for writing `.gitlab-ci.yml` configurations.

## Table of Contents

1. [Pipeline Integrity](#pipeline-integrity)
1. [References](#references)

## Pipeline Integrity

### Security Implications

The key security implications of ensuring pipeline integrity include:

1. **Supply Chain Security**: Assets should be obtained from trusted sources and their integrity verified
1. **Reproducibility**: Pipeline runs should produce consistent results when using the same inputs
1. **Auditability**: All pipeline components should be traceable and their provenance verifiable
1. **Version Control**: Changes to pipeline components should be tracked and controlled

### Docker Images

Always use SHA digests for Docker images to ensure client-side integrity verification:

```yaml
# DON'T - tags can be modified to point to malicious images
image: node:latest
image: python:3.9
image: ubuntu:20.04

# DO - use SHA digests which are immutable
image: node@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef
image: python@sha256:9876543210abcdef9876543210abcdef9876543210abcdef9876543210abcdef
```

You can find the SHA digest of an image with a specific tag using:

```shell
docker pull node:18.17.1
docker images --digests node:18.17.1
```

Prefer to pull from container registries that protect image integrity:

1. Use [protected container registries](https://gitlab.com/groups/gitlab-org/-/epics/9825) to control who can push and pull images
1. Use [immutable tags](https://gitlab.com/groups/gitlab-org/-/epics/15139) and [protected tags](https://gitlab.com/groups/gitlab-org/-/epics/15608) to prevent tag modifications in your registry

If the above recommendations cannot be followed, avoid using variables in container references as they can be modified to point to malicious images:

```yaml
# DON'T - variables can be modified to point to malicious images
image: ${CUSTOM_REGISTRY}/node:latest
image: node:${VERSION}

# As a last resort - hardcode the full reference
image: my-registry.example.com/node:18.17.1
```

### Package Dependencies

Lock down package dependencies in your builds:

```yaml
javascript:
  script:
    # DON'T - allows version ranges, potential for malicious updates
    - npm install
    - yarn install

    # DO - uses exact versions from lock files
    - npm ci
    - yarn install --frozen-lockfile

python:
  script:
    # DON'T - allows latest versions
    - pip install -r requirements.txt

    # DO - uses exact versions
    - pip install -r requirements.txt --require-hashes
    - pip install -r requirements.lock

golang:
  script:
    # DON'T - fetches latest matching versions
    - go get ./...

    # DO - uses exact versions from go.sum
    - go mod verify
    - go mod download
```

### Shell Commands and Scripts

When installing tools in a job, always specify and verify exact versions:

```yaml
terraform_job:
  script:
    # Download specific version
    - |
      wget https://releases.hashicorp.com/terraform/1.5.7/terraform_1.5.7_linux_amd64.zip
      # IMPORTANT: Always verify checksums
      echo "c0ed7bc32ee52ae255af9982c8c88a7a4c610485cf1d55feeb037eab75fa082c terraform_1.5.7_linux_amd64.zip" | sha256sum -c
      unzip terraform_1.5.7_linux_amd64.zip
      mv terraform /usr/local/bin/
    # Use the installed version
    - terraform init
    - terraform plan
```

### Version Management Tools

Use version managers when available:

```yaml
node_build:
  script:
    # Use nvm to install and use specific Node version
    - |
      curl -o- "https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh" | bash
      export NVM_DIR="$HOME/.nvm"
      [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
      nvm install 16.15.1
      nvm use 16.15.1
    - node --version  # Verify version
    - npm ci
    - npm run build
```

### Included Configurations

When including external CI configuration files:

```yaml
# DON'T - include files without version pinning
include:
  - project: 'my-group/my-project'
    file: '/templates/build.yml'
  - remote: 'https://company.com/security-scan.yml'

# DO - pin to specific revisions
include:
  - project: 'my-group/my-project'
    ref: 8b0c8b318857c8211c15c6643b0894345a238c4e  # Pin to specific commit
    file: '/templates/build.yml'
  - project: 'my-group/security'
    ref: v2.1.0  # Pin to protected tag
    file: '/templates/scan.yml'
```

For remote includes, download the file and include it from your repository instead:

```yaml
# DON'T - include remote files directly
include:
  - remote: 'https://example.com/template.yml'

# DO - download, verify, and include locally
include:
  - local: '/ci/template.yml'  # Verified and stored in repository
```

When using CI/CD components:

```yaml
# DON'T - use unversioned components
include:
  - component: 'my-group/security-scans'

# DO - pin to specific versions
include:
  - component: 'my-group/security-scans'
    version: '1.2.3'
```

## References

1. GitLab CI/CD Pipeline Configuration Reference
   <https://docs.gitlab.com/ee/ci/yaml/>
1. GitLab Pipeline Security
   <https://docs.gitlab.com/ee/ci/pipelines/pipeline_security.html>
1. CIS Docker Benchmarks
   <https://www.cisecurity.org/benchmark/docker>
1. Google Cloud - Design secure deployment pipelines
   <https://cloud.google.com/architecture/design-secure-deployment-pipelines-bp>
