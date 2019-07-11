---
type: tutorial, concepts
description: "How to migrate an existing Git repository to Git LFS with BFG."
last_updated: 2019-07-11
---

# Migrate a Git repo into Git LFS with BFG

When you want to migrate an existing repository to Git FLS,
only tracking the files doesn't actually convert them to LFS.

For all the files, small and large, Git preserves their history.
Therefore, to migrate files to LFS you first need to clean up
the repository's history, then convert the files, then track
them with LFS.

To do so, one of the methods is using
[BFG](https://rtyley.github.io/bfg-repo-cleaner/)
to convert the files through a mirror repo.

CAUTION: **Warning:**
The method described on this guide rewrites Git history. Make sure
to back up your repo before beginning and use it at your own risk.

For more information on Git LFS, see the [references](#references)
below.

## Requirements

Before beginning, make sure:

- You have enough LFS storage for the files you want to convert.
  This needs to fit the files as they are now, and at all times
  in past history.
- All the team members you share the repo with have pushed all changes.
  Branches based on the repo before applying this method cannot be merged.

To follow this tutorial, you'll need:

- Maintainer permissions to the existing Git repository
  you'd like to migrate to LFS with access through the command line.
- [Git](https://git-scm.com/book/en/v2/Getting-Started-Installing-Git)
  and [Java Runtime Environment](https://www.java.com/en/download/manual.jsp)
  (Java 7 or above) installed locally.
- Install BFG locally:

    ```bash
    brew install bfg
    ```

- Install Git LFS locally:

    ```bash
    brew install git-lfs
    ```

_Note that this guide was tested on macOS Mojave. For other
operating systems the instructions may be different._

## Steps

Consider an upstream project, `git@gitlab.com:gitlab-tests/test-git-lfs-repo-migration.git`.

1. Clone `--mirror` the repo:

    Cloning with the mirror flag will create a bare repository.
    This ensures you get all the branches within the repo.

    It creates a directory called `<repo-name>.git`, mirroring
    the upstream project:

    ```bash
    git clone --mirror git@gitlab.com:gitlab-tests/test-git-lfs-repo-migration.git
    ```

1. Back up your repository:

    Create a copy of your repo's local directory so that you can
    recover it in case something goes wrong.

1. Convert the Git history with BFG:

    ```bash
    bfg --convert-to-git-lfs "*.{png,mp4,jpg,gif}" --no-blob-protection test-git-lfs-repo-migration.git
    ```

1. Clean up the repo:

    ```bash
    cd path/to/mirror/repo
    git reflog expire --expire=now --all && git gc --prune=now --aggressive
```

1. Init Git LFS in the mirror repo:

    ```bash
    git lfs install
    ```

1. Unprocted the default branch:

    Navigate to your project's **Settings > Repository** and
    expand **Protected Branches**. Scroll down to locate the
    protected branches and click **Unprotect** the default
    branch, otherwise you can't force push to that branch.

1. Force-push to GitLab:

    ```bash
    git push --force
    ```

1. Track the files you want with LFS:

    ```bash
    cd path/to/upstream/repo
    # You may need to reset your local copy with upstream's `master` after force-pushing from the mirror:
    git reset --hard origin/master
    git lfs track "*.gif" "*.png" "*.jpg" "*.psd" "*.mp4" ".gitattributes"
    ```

    See also the [alternative methods of tracking files with LFS](../../../workflow/lfs/migrate_from_git_annex_to_git_lfs.md#enabling-git-lfs-in-your-repo).

## References

- [Getting Started with Git LFS](https://about.gitlab.com/2017/01/30/getting-started-with-git-lfs-tutorial/)
- [Migrate from Git Annex to Git LFS](../../../workflow/lfs/migrate_from_git_annex_to_git_lfs.md)
- [GitLab's Git LFS user documentation](../../../workflow/lfs/manage_large_binaries_with_git_lfs.md)
- [GitLab's Git LFS administrator documentation](../../../workflow/lfs/lfs_administration.md)

---

_This tutorial was inspired by the guide
[Use BFG to migrate a repo to Git LFS](https://confluence.atlassian.com/bitbucket/use-bfg-to-migrate-a-repo-to-git-lfs-834233484.html)._
