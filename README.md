# GitLab Duo with Amazon Q Feature Branch

This is the development feature branch for GitLab Duo with Amazon Q. Please [see the default branch](https://gitlab.com/gitlab-org/gitlab/-/blob/master/README.md) for the original `README.md` content.

## More info

* [AWS Docs](https://docs.aws.amazon.com/amazonq/latest/qdeveloper-ug/gitlab-with-amazon-q.html)
* [GitLab Docs](https://docs.gitlab.com/ee/user/duo_amazon_q/index.html)

## Try it out

We are actively working on migrating this feature branch to the default branch, in order to make this feature available
to GitLab instances.

In the meantime, try out a GitLab Duo with Amazon Q learning lab environment from the [homepage](https://about.gitlab.com/aws).

## For Developers

Here's how developers can use the [GitLab Development Kit (GDK)](https://gitlab.com/gitlab-org/gitlab-development-kit)
and this branch to contribute to the GitLab Duo with Amazon Q feature. A lot of this also comes from the
[Instructions for setting up GitLab Duo features in the local development environment](https://docs.gitlab.com/ee/development/ai_features/index.html):

1. [Install and initialize the GDK](https://gitlab.com/gitlab-org/gitlab-development-kit/-/blob/main/doc/index.md).
1. In your GDK directory, add a `env.runit` file with:  
   ```shell
   export AI_GATEWAY_URL=https://ai-gateway-panda.runway.gitlab.net
   ```
1. In the GDK's `gitlab` directory, checkout the `gitlab-duo-with-amazon-q-preview` branch.
1. Setup [AI features](https://docs.gitlab.com/ee/development/ai_features/index.html#required-setup-licenses-in-gitlab-rails):
    1. In the GDK directory, start the GDK with:  
       ```shell
       gdk start
       ```
    1. In a browser, visit your GDK's `gitlab` instance (based on your configuration).
    1. Follow the [process to obtain an EE license](https://handbook.gitlab.com/handbook/engineering/developer-onboarding/#working-on-gitlab-ee-developer-licenses) for your local instance and [upload the license](https://docs.gitlab.com/ee/administration/license_file.html). 
    1. Run this rake task to setup Duo features for the instance:
       ```shell
       bundle exec 'rake gitlab:duo:setup_instance'
       ```
    1. Restart the GDK:
       ```shell
       gdk restart
       ```
1. Enable the feature flag `amazon_q_integration`.
    1. In the GDK's `gitlab` directory, run the following:
       ```shell
       echo "Feature.enabled?(:amazon_q_integration)" | rails c
       ```
1. Setup GitLab Duo with Amazon Q:
    1. Make sure the GDK is running and the feature branch `gitlab-duo-with-amazon-q-preview` is checked out.
    1. In a browser, visit your GDK's `gitlab` instance.
    1. Sign in as an admin user and go to **Admin** > **Settings** > **General**.
    1. Expand the settings section **GitLab Duo with Amazon Q** and click **View configuration setup**.
    1. Follow the configuration instructions and click **Save changes**.
    1. **NOTE:** For local GitLab development, the full integration might not be required. You can comment out the AI Gateway request from the integration
    to move forward with development. The integration won't work, but this
    will unblock some development efforts:  
       <details>
       <summary>Patch</summary>

       ```patch
       diff --git a/ee/app/services/ai/amazon_q/create_service.rb b/ee/app/services/ai/amazon_q/create_service.rb
       index 813ea040eb5b..06803fa45a82 100644
       --- a/ee/app/services/ai/amazon_q/create_service.rb
       +++ b/ee/app/services/ai/amazon_q/create_service.rb
       @@ -33,7 +33,7 @@ def create_amazon_q_onboarding
 
                return unless find_or_create_oauth_app
                return unless settings.update(duo_amazon_q_oauth_application_id: @application.id)
       -        return unless register_oauth_application_with_amazon
       +        # return unless register_oauth_application_with_amazon
 
                settings.update(duo_amazon_q_ready: true)
              end
       
       ```

       </details>
