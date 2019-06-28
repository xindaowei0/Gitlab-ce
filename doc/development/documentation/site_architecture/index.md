---
description: "Learn how GitLab's documentation website is architectured."
---

# Documentation site architecture

Learn how we build and architecture [`gitlab-docs`](https://gitlab.com/gitlab-com/gitlab-docs)
and deploy it to <https://docs.gitlab.com>.

## Repository

While the source of the documentation content is stored in GitLab's respective product
repositories, the source that is used to build the documentation site _from that content_
is located at <https://gitlab.com/gitlab-com/gitlab-docs>.

The following diagram illustrates the relationship between the repositories
from where content is sourced, the `gitlab-docs` project, and the published output.

```mermaid
graph LR
  subgraph "GitLab Projects"
    A[gitlab-ce/doc]
    click A "https://gitlab.com/gitlab-org/gitlab-ce/tree/master/doc" "GitLab CE docs"
    B[gitlab-ee/doc]
    click B "https://gitlab.com/gitlab-org/gitlab-ee/tree/master/doc" "GitLab EE docs"
    C[gitlab-runner/docs]
    click C "https://gitlab.com/gitlab-org/gitlab-runner/tree/master/docs"
    D[omnibus-gitlab/doc]
    click D "https://gitlab.com/gitlab-org/omnibus-gitlab/tree/master/doc" "Omnibus Gitlab docs"
    E[charts/doc]
    click E "https://gitlab.com/charts/gitlab/tree/master/doc" "GitLab Helm Chart"
    F[gitlab-docs]
    click F "https://gitlab.com/gitlab-com/gitlab-docs" "GitLab Docs"
    A --> F
    B --> F
    C --> F
    D --> F
    E --> F
  end
  F -- Build pipeline --> G
  subgraph "GitLab Pages"
    G[docs.gitlab.com]
    click G "https://docs.gitlab.com" "GitLab Documentation Site"
    H[/ce/]
    click H "https://docs.gitlab.com/ce/" "GitLab CE"
    I[/ee/]
    click I "https://docs.gitlab.com/ee/" "GitLab EE"
    J[/runner/]
    click J "https://docs.gitlab.com/runner/" "GitLab Runner"
    K[/omnibus/]
    click K "https://docs.gitlab.com/omnibus/" "GitLab Omnibus"
    L[/charts/]
    click L "https://docs.gitlab.com/charts/" "GitLab Helm Chart"
    G --> H
    G --> I
    G --> J
    G --> K
    G --> L
  end
```

See the [README there](https://gitlab.com/gitlab-com/gitlab-docs/blob/master/README.md)
for detailed information.

## Assets

To provide an optimized site structure, design, and a search-engine friendly
website, along with a discoverable documentation, we use a few assets for
the GitLab Documentation website.

### Libraries

- [Bootstrap 3.3 components](https://getbootstrap.com/docs/3.3/components/)
- [Bootstrap 3.3 JS](https://getbootstrap.com/docs/3.3/javascript/)
- [jQuery](https://jquery.com/) 3.2.1
- [Clipboard JS](https://clipboardjs.com/)
- [Font Awesome 4.7.0](https://fontawesome.com/v4.7.0/icons/)

### SEO

- [Schema.org](https://schema.org/)
- [Google Analytics](https://marketingplatform.google.com/about/analytics/)
- [Google Tag Manager](https://developers.google.com/tag-manager/)

## Global nav

To understand how the global nav (left sidebar) is built, please
read through the [global navigation](global_nav.md) doc.

## Deployment

The docs site is deployed to production with GitLab Pages, and previewed in
merge requests with Review Apps.

The deployment aspects will be soon transferred from the [original document](https://gitlab.com/gitlab-com/gitlab-docs/blob/master/README.md)
to this page.

<!--
## Repositories

TBA

## Search engine

TBA

## Versions

TBA

## Helpers

TBA
-->
