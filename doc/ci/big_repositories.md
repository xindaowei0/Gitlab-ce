# Optimising GitLab for large repositories

> GitLab Runner 11.10 is required

The big repositories consiting of more than 50k files in worktree
very often require very special consideration due to taking
a long time to clone and checkout.

Such scenario is handled very well by GitLab and Runner,
but requires an optimised configuration to do an efficient
set of operations.

The features mentioned here require GitLab Runner at least 11.10.

The general guidelines for handling big repositories are simple, each of these items
is described in more detail in the sections below:

1. Ensure that you always fetch incrementally, not clone that results in recreating all worktree,
1. Ensure that you always use shallow clone as this reduces data transfer,
1. Ensure that you control the clone directory if you heavily use fork-based workflow,
1. Ensure that you optimise your clean flags to ensure that you are removing data that might be affecting your build,
   but for example not caches.

## Shallow clone

GitLab and GitLab Runner by default always perform a full clone.
It does mean that all from GitLab all changes are being received,
which very often results in receiving a number of extra commit logs.

Ideally, you should always prefer to use `GIT_DEPTH` with some small number,
like 10. This will instruct GitLab Runner to perform shallow clone.
Shallow clone makes Git to request only latest set of changes for given branch,
up to desired number of commits as defined by `GIT_DEPTH` variable.

This significantly speeds-up fetching of changes from Git repository,
especially if repository has a very long backlog consisting of number
of big files, as we effectively reduce amount of data transfer.

Consider that shallow clone makes GitLab Runner to fetch only given branch,
it does not fetch any other branches nor tags.

```yaml
variables:
  GIT_DEPTH: 10

test:
  script:
    - ls -al
```

## Git strategy

GitLab is by default configured to always prefer `GIT_STRATEGY: fetch` strategy.
The `GIT_STRATEGY: fetch` strategy prefers to re-use an existing worktrees if found
on disk. This has significant implications over `GIT_STRATEGY: clone` strategy
as in case of clones, if worktree is found it is being removed before clone.

Usage of `fetch` is preferred, as it reduces amount of data to transfer, and
does not really impact the operations that you might do on repository from CI.

However, the `fetch` does require to have previous worktree. This does work rather
well in scenarios when you use `shell` or `docker` executor. These by default do
try to preserve worktrees and try to re-use them by default. Consider that this
does not work today for `kubernetes` executor and has limitations when working on
`docker+machine`. `kubernetes` executor today always clones into ephemeral directory.

```yaml
variables:
  GIT_STRATEGY: fetch
  GIT_STRATEGY: clone
```

GitLab does also offer `GIT_STRATEGY: none` this disables any fetch and checkout commands
done by GitLab leaving it up-to you to do them.

## Git clone path

The `GIT_CLONE_PATH` allows you to control where do you clone your sources into.
This can have implications if you heavily use big repositories with fork workflow.
Fork workflow from GitLab Runner perspective is stored as separate repository 
with separate worktree. That means that GitLab Runner cannot optimise the usage
of worktrees and you might have to instruct GitLab Runner to use that.

In such cases, ideally you want to make executor of GitLab Runner to be used only
for the given project and not share it across different projects to make this
process more efficient.

The `GIT_CLONE_PATH` has to be within the `$CI_BUILDS_DIR`. Currently,
it is impossible to pick any path from disk.

## Git clean flags

The `GIT_CLEAN_FLAGS` allows you to control whether you require or not
the `git clean` to be executed for each of your CI job.
GitLab by default does ensure that you have your worktree to be on the given SHA,
and that your repository is clean.

The `GIT_CLEAN_FLAGS` when set to `none` is disabled. This on very big repositories
might be desired as it is fairly disk I/O expensive operation. Controling that
with `GIT_CLEAN_FLAGS: -ffdx -e .build/` for example allows you to control and
disable removal of some directories within worktree between subsequent runs,
which can speed-up the incremental builds. This has the biggest effect
if you re-use existing machines, and have an existing worktree that you can re-use
for builds.

For exact parameters accepted by `GIT_CLEAN_FLAGS` take a look at documentation
describing[git clean](https://git-scm.com/docs/git-clean). Consider, that
available parameters are dependent on used Git version.

## Fork-based workflow

Following the recipes from the above lets consider that we want to:

1. Optimise big project (more than 50k files in directory),
1. Workflow using forks for contributing,
1. Re-using existing worktrees: have a preconfigured runners that a pre-cloned with repositories,
1. Runner assigned to project only and all forks,

Lets consider the following two examples, one using `shell` executor and
other using `docker` executor.

### `shell` executor

Lets assume that you have the following [config.toml](https://docs.gitlab.com/runner/configuration/advanced-configuration.html).

```toml
concurrent = 4

[[runners]]
  url = "GITLAB_URL"
  token = "TOKEN"
  executor = "shell"
  builds_dir = "/builds"
  cache_dir = "/cache"

  [runners.custom_build_dir]
    enabled = true
```

This `config.toml` does:

1. Use `shell` executor,
1. Specifies a custom `/builds` directory where all clones gonna be stored.
1. Enables ability to specify `GIT_CLONE_PATH`,
1. Runs at most 4 jobs at once.

### `docker` executor

Lets assume that you have the following [config.toml](https://docs.gitlab.com/runner/configuration/advanced-configuration.html).

```toml
concurrent = 4

[[runners]]
  url = "GITLAB_URL"
  token = "TOKEN"
  executor = "docker"
  builds_dir = "/builds"
  cache_dir = "/cache"

  [runners.docker]
    volumes = ["/builds:/builds", "/cache:/cache"]
```

This `config.toml` does:

1. Use `docker` executor,
1. Specifies a custom `/builds` directory on disk where all clones gonna be stored,
   we host mount the `/builds` directory to make it re-usable between subsequent runs
   and be allowed to override the cloning strategy,
1. We don't need to enable ability to specify `GIT_CLONE_PATH` as it is enabled by default,
1. Runs at most 4 jobs at once.

### Our `.gitlab-ci.yml`

Once we have executor configure we need to fine tune our `.gitlab-ci.yml`.

Our pipeline would be the most performant if we would use the following `.gitlab-ci.yml`:

```yaml
variables:
  GIT_DEPTH: 10
  GIT_CLONE_PATH: $CI_BUILDS_DIR/$CI_CONCURRENT_ID/$CI_PROJECT_NAME

build:
  script: ls -al
```

The above configuration makes us to use a:

1. Shallow clone of 10 to speed-up subsequent `git fetch`,
1. Custom clone path to make it possible to re-use worktrees between parent project and all forks,
   as key we use unique `$CI_CONCURRENT_ID`.

Why use `$CI_CONCURRENT_ID`? The main reason is to ensure that worktrees used are not conflicting
between projects. The `$CI_CONCURRENT_ID` represents an unique identifier within the given executor,
so as long as we use it to construct the path it is guaranteed that this directory will not conflict
with other concurrent jobs running.

### Store custom clone options in `config.toml`

Ideally, all configuration related to job configuration should be stored in `.gitlab-ci.yml`,
but sometimes it is desirable to make these schemes to be part of Runner configuration.

In the above example of Forks, making this configuration discoverable for Users maybe preferred,
but this bring administrative overhead as the `.gitlab-ci.yml` needs to be updated for each branch.
In such cases it might be desirable to keep `.gitlab-ci.yml` clone path agnostic, but make it
a configuration of Runner.

We can extend our [config.toml](https://docs.gitlab.com/runner/configuration/advanced-configuration.html)
with the following specification that will be used by Runner if `.gitlab-ci.yml` will not override it:

```toml
concurrent = 4

[[runners]]
  url = "GITLAB_URL"
  token = "TOKEN"
  executor = "docker"
  builds_dir = "/builds"
  cache_dir = "/cache"

  environment = [
    "GIT_DEPTH=10",
    "GIT_CLONE_PATH=$CI_BUILDS_DIR/$CI_CONCURRENT_ID/$CI_PROJECT_NAME"
  ]

  [runners.docker]
    volumes = ["/builds:/builds", "/cache:/cache"]
```

This makes the cloning configuration to be part of given runner,
and does not require to update each `.gitlab-ci.yml`.
