## Test against an Omnibus (Self-managed) installation

1. Navigate to gems/gitlab-omnibus folder to use the
   Omnibus Orchestrator to help you manage your test environment
2. Tweak any necessary Omnibus settings in 
   gitlab-omnibus/lib/gitlab/omnibus/lib/deployment/configurations/default.yml 
   for default GitLab self-managed installations
3. Run `bundle exec omnibus create deployment docker` 
   to create an Omnibus (Self-managed) instance 
   running in Docker on your local machine
4. Access the instance at the URL outputted in the terminal
   once the above command has completed
5. Use the following credentials to access the instance:
   👉 Username: `root`
   👉 Password: `5iveL!fe`
6. Destroy the test environment by running 
   `bundle exec omnibus destroy docker gitlab`



