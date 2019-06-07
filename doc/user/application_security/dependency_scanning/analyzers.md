# Dependency Scanning Analyzers **[ULTIMATE]**

Dependency Scanning relies on underlying third party tools that are wrapped into
what we call "Analyzers". An analyzer is a
[dedicated project](https://gitlab.com/gitlab-org/security-products/analyzers)
that wraps a particular tool to:

- Expose its detection logic.
- Handle its execution.
- Convert its output to the common format.

This is achieved by implementing the [common API](https://gitlab.com/gitlab-org/security-products/analyzers/common).

Dependency Scanning supports the following official analyzers:

- [bundler-audit](https://gitlab.com/gitlab-org/security-products/analyzers/bundler-audit)
- [gemnasium](https://gitlab.com/gitlab-org/security-products/analyzers/gemnasium)
- [gemnasium-maven](https://gitlab.com/gitlab-org/security-products/analyzers/gemnasium-maven)
- [gemnasium-python](https://gitlab.com/gitlab-org/security-products/analyzers/gemnasium-python)
- [retire.js](https://gitlab.com/gitlab-org/security-products/analyzers/retire.js)

The analyzers are published as Docker images that Dependency Scanning will use
to launch dedicated containers for each analysis.

Dependency Scanning is pre-configured with a set of **default images** that are
officially maintained by GitLab, but users can also integrate their own
**custom images**.

Any custom change can be achieved by using an
[environment variable in your `.gitlab-ci.yml`](index.md##customizing-the-dependency-scanning-settings).

## Default analyzers

It is possible to override the pre-configured default analyzers that GitLab provides.

### Using a custom Docker mirror

You can switch to a custom Docker registry that provides the official analyzer
images under a different prefix. For instance, the following instructs Dependency
Scanning to pull `my-docker-registry/gl-images/gemnasium`
instead of `registry.gitlab.com/gitlab-org/security-products/analyzers/gemnasium`:

```sh
DS_ANALYZER_IMAGE_PREFIX=my-docker-registry/gl-images
```

Please note that this configuration requires that your custom registry provides
images for all the official analyzers.

### Selecting specific analyzers

You can select the official analyzers you want to run. Here's how to enable
`bundler-audit` and `gemnasium` while disabling all the other official ones:

```sh
DS_DEFAULT_ANALYZERS="bundler-audit,gemnasium
```

### Disabling all analyzers

Setting `DS_DEFAULT_ANALYZERS` to an empty string will disable all the default analyzers.

```sh
DS_DEFAULT_ANALYZERS=""
```

## Custom Analyzers

You can provide your own analyzers as a comma separated list of Docker images.
Here's how to add `analyzers/nugget` and `analyzers/perl` to the default images:

```sh
DS_ANALYZER_IMAGES=analyzers/nugget,analyzers/perl
```

Please note that this configuration doesn't benefit from the integrated
detection step. Dependency Scanning has to fetch and spawn each Docker image
to establish whether the custom analyzer can scan the source code.

## Analyzers Data

| Property \ Tool                       |      Gemnasium     |    bundler-audit   |     Retire.js      |
|---------------------------------------|:------------------:|:------------------:|:------------------:|
| Severity                              | ❌ | ✅ | ✅ |
| Title                                 | ✅ | ✅ | ✅ |
| File                                  | ✅ | ⚠  | ✅ |
| Start line                            | ❌ | ❌ | ❌ |
| End line                              | ❌ | ❌ | ❌ |
| External ID (e.g., CVE)               | ✅ | ✅ | ⚠  |
| URLs                                  | ✅ | ✅ | ✅ |
| Internal doc/explanation              | ✅ | ❌ | ❌ |
| Solution                              | ✅ | ✅ | ❌ |
| Confidence                            | ❌ | ❌ | ❌ |
| Affected item (e.g. class or package) | ✅ | ✅ | ✅ |
| Source code extract                   | ❌ | ❌ | ❌ |
| Internal ID                           | ✅ | ❌ | ❌ |
| Date                                  | ✅ | ❌ | ❌ |
| Credits                               | ✅ | ❌ | ❌ |

- ✅ => we have that data
- ⚠ => we have that data but it's partially reliable, or we need to extract that data from unstructured content
- ❌ => we don't have that data or it would need to develop specific or inefficient/unreliable logic to obtain it.

The values provided by these tools are heterogeneous so they are sometimes
normalized into common values (e.g., `severity`, `confidence`, etc).
This mapping usually happens in the analyzer's `convert` command.
