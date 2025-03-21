---
stage: Verify
group: Pipeline Execution
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
title: Review apps
---

{{< details >}}

- Tier: Free, Premium, Ultimate
- Offering: GitLab.com, GitLab Self-Managed, GitLab Dedicated

{{< /details >}}

Review apps are temporary testing environments that are created automatically for each branch or merge request.
They allow you to preview and validate changes without having to set up a local development environment.

Review apps are built on [dynamic environments](../environments/_index.md#create-a-dynamic-environment),
which let you create a unique environment for each branch or merge request.

![Merged result pipeline status with link to review app](img/review_apps_preview_in_mr_v16_0.png)

With review apps, you can:

- Preview changes in a real environment without setting up locally.
- Share working versions of features through a URL.
- Test changes in an environment similar to production.
- Get feedback early in the development cycle.

{{< alert type="note" >}}

If you have a Kubernetes cluster, you can set up review apps automatically using [Auto DevOps](../../topics/autodevops/_index.md).

{{< /alert >}}

## Review app workflow

```mermaid
%%{init: { "fontFamily": "GitLab Sans" }}%%
flowchart TD
    accTitle: Continuous delivery workflow with review apps
    accDescr: Diagram showing the continuous delivery pipeline with review apps, from topic branch through review, merge, staging, to production.

    subgraph Branches
        TopicBranch[Topic branch]
        DefaultBranch[Default branch]
    end

    subgraph ReviewProcess
        Commit[Commit to topic branch]
        ReviewApp[Review app]
        Review[Code review]
        Feedback[Review feedback]
        Approval[MR approved]
    end

    subgraph Deployment
        Merge[Merge to default branch]
        Staging[Staging]
        StagingApproval[Staging approval]
        Production[Production]
    end

    TopicBranch -->|Push commit| Commit
    Commit -->|Builds| ReviewApp
    ReviewApp --> Review
    Review -->|Requested changes| Feedback
    Feedback -->|Fixes & new commit| ReviewApp
    Review -->|Approved| Approval
    Approval --> Merge
    DefaultBranch -->|Receives| Merge
    Merge -->|Auto-deploy| Staging
    Staging --> StagingApproval
    StagingApproval -->|Approved| Production

    classDef branchNode fill:#e1e1e1,stroke:#666,stroke-width:1px
    classDef processNode fill:#f9f9f9,stroke:#666,stroke-width:1px
    classDef deployNode fill:#f5f5f5,stroke:#666,stroke-width:1px
    classDef feedbackNode fill:#fff0dd,stroke:#f90,stroke-width:1px
    classDef approvalNode fill:#dfd,stroke:#6a6,stroke-width:1px
    classDef prodNode fill:#d5f5ff,stroke:#0095cd,stroke-width:1px

    class TopicBranch,DefaultBranch branchNode
    class Commit,ReviewApp,Review processNode
    class Merge,Staging,StagingApproval deployNode
    class Feedback feedbackNode
    class Approval approvalNode
    class Production prodNode
```

## Configure review apps

Configure review apps when you want to provide a preview environment of your application for each branch or merge request.

Prerequisites:

- You must have at least the Developer role for the project.
- You must have a GitLab Runner [installed](https://docs.gitlab.com/runner/install/) and [configured for deployment](https://docs.gitlab.com/runner/configuration/advanced-configuration/#the-runners-section).
- You must set up the infrastructure to host and deploy the review apps.

To configure review apps in your project:

1. On the left sidebar, select **Search or go to** and find your project.
1. Select **Build > Pipeline editor**.
1. In your `.gitlab-ci.yml` file, add a job that creates a [dynamic environment](../environments/_index.md#create-a-dynamic-environment) using the [`${CI_COMMIT_REF_SLUG}`](../variables/predefined_variables.md#predefined-variables) predefined variable:

   ```yaml
   review_app:
     stage: deploy
     script:
       - echo "Deploy to review app environment"
       # Add your deployment commands here
     environment:
       name: review/${CI_COMMIT_REF_SLUG}
       url: https://${CI_COMMIT_REF_SLUG}.example.com
       on_stop: stop_review_app
     rules:
       - if: $CI_COMMIT_BRANCH && $CI_COMMIT_BRANCH != $CI_DEFAULT_BRANCH
   ```

1. Optional. Add a job to [manually stop](#manual-stop) the review app when it's no longer needed.
1. Enter a commit message and select **Commit changes**.

### Use the review apps template

GitLab provides a built-in template that's configured for merge request pipelines by default.

To use and customize this template:

1. On the left sidebar, select **Search or go to** and find your project.
1. Select **Operate > Environments**.
1. Select **Enable review apps**.
1. From the **Enable Review Apps** dialog that appears, copy the YAML template:

     ```yaml
     deploy_review:
       stage: deploy
       script:
         - echo "Add script here that deploys the code to your infrastructure"
       environment:
         name: review/${CI_COMMIT_REF_NAME}
         url: https://${CI_ENVIRONMENT_SLUG}.example.com
       rules:
         - if: $CI_PIPELINE_SOURCE == "merge_request_event"
     ```

1. Select **Build > Pipeline editor**.
1. Paste the template into your `.gitlab-ci.yml` file.
1. Customize the template based on your deployment needs:

   - Modify the deployment script and environment URL to work with your infrastructure.
   - Adjust the rules section if you want to trigger review apps for branches even without merge requests.

   For example, to deploy a Node.js application to Heroku:

   ```yaml
   deploy_review:
     stage: deploy
     image: ruby:latest
     script:
       - apt-get update -qy
       - apt-get install -y ruby-dev
       - gem install dpl
       - dpl --provider=heroku --app=$HEROKU_APP_NAME --api-key=$HEROKU_API_KEY
     environment:
       name: review/${CI_COMMIT_REF_NAME}
       url: https://$HEROKU_APP_NAME.herokuapp.com
       on_stop: stop_review_app
     rules:
       - if: $CI_PIPELINE_SOURCE == "merge_request_event"
   ```

1. Enter a commit message and select **Commit changes**.

### Configure stopping review apps

You can configure your review apps to be stopped either manually or automatically to conserve resources.

#### Manual stop

To configure manual stopping for review apps:

1. In your deployment job, add the `on_stop` parameter that references a stop job:

   ```yaml
   deploy_review:
     stage: deploy
     script:
       - echo "Deploy to review app environment"
     environment:
       name: review/${CI_COMMIT_REF_NAME}
       url: https://${CI_ENVIRONMENT_SLUG}.example.com
       on_stop: stop_review_app   # References the job name defined below
     resource_group: review-apps
     rules:
       - if: $CI_PIPELINE_SOURCE == "merge_request_event"
   ```

1. Define a stop job in your `.gitlab-ci.yml` file that contains your cleanup commands:

   ```yaml
   stop_review_app:
     stage: deploy
     script:
       - echo "Stop review app"
       # Add your cleanup commands here
     environment:
       name: review/${CI_COMMIT_REF_NAME}
       action: stop
     resource_group: review-apps
     rules:
       - if: $CI_PIPELINE_SOURCE == "merge_request_event"
         when: manual
   ```

With this configuration, you can:

- Run the stop job from the pipeline view.
- Stop the environment from the **Environments** page.

For more information, see [Stop an environment by using the UI](../environments/_index.md#stop-an-environment-by-using-the-ui).

#### Automatic stop

To configure automatic stopping after a certain period:

1. Configure the [deployment job and stop job](#manual-stop) as shown in the manual stopping section.
1. Add the `auto_stop_in` parameter to the deployment job's environment configuration:

   ```yaml
   review_app:
     script: deploy-review-app
     environment:
       name: review/$CI_COMMIT_REF_SLUG
       on_stop: stop_review_app
       auto_stop_in: 1 week  # Automatically stops after one week
     resource_group: review-apps
     rules:
       - if: $CI_MERGE_REQUEST_ID

   stop_review_app:
     script: stop-review-app
     environment:
       name: review/$CI_COMMIT_REF_SLUG
       action: stop
     resource_group: review-apps
     rules:
       - if: $CI_MERGE_REQUEST_ID
         when: manual
   ```

With this configuration:

- Each commit on a merge request triggers the `review_app` job that deploys the latest change and resets the expiry period.
- If the environment is inactive for more than a week, GitLab automatically triggers the `stop_review_app` job to stop the environment.

For more information, see [Stop an environment after a certain time period](../environments/_index.md#stop-an-environment-after-a-certain-time-period).

### Access a review app

To deploy and access a review app:

1. Go to your merge request.
1. Optional. If the review app job is manual, select **Run** ({{< icon name="play" >}}) to trigger the deployment.
1. When the pipeline finishes, select **View app** to open the review app in your browser.

## Example implementations

These projects demonstrate different review app implementations:

| Project                                                                                 | Configuration file |
| --------------------------------------------------------------------------------------- | ------------------ |
| [NGINX](https://gitlab.com/gitlab-examples/review-apps-nginx)                           | [`.gitlab-ci.yml`](https://gitlab.com/gitlab-examples/review-apps-nginx/-/blob/b9c1f6a8a7a0dfd9c8784cbf233c0a7b6a28ff27/.gitlab-ci.yml#L20) |
| [OpenShift](https://gitlab.com/gitlab-examples/review-apps-openshift)                   | [`.gitlab-ci.yml`](https://gitlab.com/gitlab-examples/review-apps-openshift/-/blob/82ebd572334793deef2d5ddc379f38942f3488be/.gitlab-ci.yml#L42) |
| [HashiCorp Nomad](https://gitlab.com/gitlab-examples/review-apps-nomad)                 | [`.gitlab-ci.yml`](https://gitlab.com/gitlab-examples/review-apps-nomad/-/blob/ca372c778be7aaed5e82d3be24e98c3f10a465af/.gitlab-ci.yml#L110) |
| [GitLab Documentation](https://gitlab.com/gitlab-org/technical-writing/docs-gitlab-com) | [`build.gitlab-ci.yml`](https://gitlab.com/gitlab-org/technical-writing/docs-gitlab-com/-/blob/bdbf11814428a06e82d7b712c72b5cb53c750f29/.gitlab/ci/build.gitlab-ci.yml#L73-76) |
| [`https://about.gitlab.com/`](https://gitlab.com/gitlab-com/www-gitlab-com/)            | [`.gitlab-ci.yml`](https://gitlab.com/gitlab-com/www-gitlab-com/-/blob/6ffcdc3cb9af2abed490cbe5b7417df3e83cd76c/.gitlab-ci.yml#L332) |
| [GitLab Insights](https://gitlab.com/gitlab-org/gitlab-insights/)                       | [`.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab-insights/-/blob/9e63f44ac2a5a4defc965d0d61d411a768e20546/.gitlab-ci.yml#L234) |

Other examples of review apps:

- <i class="fa-youtube-play" aria-hidden="true"></i>
  [Cloud Native Development with GitLab](https://www.youtube.com/watch?v=jfIyQEwrocw).
- [Review apps for Android](https://about.gitlab.com/blog/2020/05/06/how-to-create-review-apps-for-android-with-gitlab-fastlane-and-appetize-dot-io/).

## Route maps

Route maps let you navigate directly from source files to their corresponding public pages on the [review app environment](../environments/_index.md).
This feature makes it easier to preview specific changes in your merge requests.

When configured, route maps enhance the review app experience by adding:

- Direct links to changed pages from the merge request widget.
- **View** buttons in file diffs and the file browser.

### Configure route maps

To set up route maps:

1. Create a file in your repository at `.gitlab/route-map.yml`.
1. Define mappings between source paths (in your repository) and public paths (on your website).

The route map is a YAML array where each entry maps a `source` path to a `public` path.

#### Route map syntax

Each mapping in the route map follows this format:

```yaml
- source: 'path/to/source/file'  # Source file in repository
  public: 'path/to/public/page'  # Public page on the website
```

You can use two types of mapping:

- **Exact match**: Uses string literals enclosed in single quotes
- **Pattern match**: Uses regular expressions enclosed in forward slashes

For pattern matching with regular expressions:

- The regex must match the entire source path (`^` and `$` anchors are implied).
- You can use capture groups `()` that can be referenced in the `public` path.
- Reference capture groups using `\N` expressions in order of occurrence (`\1`, `\2`, etc.).
- Escape slashes (`/`) as `\/` and periods (`.`) as `\.`.

GitLab evaluates mappings in order of definition. The first `source` expression that matches determines the `public` path.

### Example route map

The following example shows a route map for [Middleman](https://middlemanapp.com), a static site generator used for the [GitLab website](https://about.gitlab.com):

```yaml
# Team data
- source: 'data/team.yml'  # data/team.yml
  public: 'team/'  # team/

# Blogposts
- source: /source\/posts\/([0-9]{4})-([0-9]{2})-([0-9]{2})-(.+?)\..*/  # source/posts/2017-01-30-around-the-world-in-6-releases.html.md.erb
  public: '\1/\2/\3/\4/'  # 2017/01/30/around-the-world-in-6-releases/

# HTML files
- source: /source\/(.+?\.html).*/  # source/index.html.haml
  public: '\1'  # index.html

# Other files
- source: /source\/(.*)/  # source/images/blogimages/around-the-world-in-6-releases-cover.png
  public: '\1'  # images/blogimages/around-the-world-in-6-releases-cover.png
```

In this example:

- The mappings are evaluated in order.
- The third mapping ensures that `source/index.html.haml` matches `/source\/(.+?\.html).*/` instead of the catch-all `/source\/(.*)/`.
- This produces a public path of `index.html` instead of `index.html.haml`.

### View mapped pages

After you configure route maps, you can access the mapped pages.

To view the mapped pages:

- In the merge request widget:

  - Select **View app** to go to the environment URL set in the `.gitlab-ci.yml` file.
    The list shows up to 5 matched items from the route map (with filtering if more are available).

  ![Merge request widget with route maps showing matched items and filter bar](img/mr_widget_route_maps_v17_11.png)

- In file diffs, select **View** ({{< icon name="external-link" >}}) next to the file.
- In the file browser, select **View** ({{< icon name="external-link" >}}) next to the file.
