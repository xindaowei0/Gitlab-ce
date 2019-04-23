# Writing e2e tests step-by-step

In this tutorial, you will find different examples, and the steps involved, in the creation of end-to-end (_e2e_) tests for GitLab CE and GitLab EE, using GitLab-QA.

This document covers the following items:

1. Identifying the [DevOps stage](https://about.gitlab.com/stages-devops-lifecycle/) of the feature that you are going to cover with _e2e_ tests
2. Creating the skeleton of the test file (`*_._spec.rb`)
3. The first version of the test logic
4. Evolving the test to use [Page Objects](./qa/page/README.md)
5. Evolving the test to use resources

## The first example

We will use the [scoped labels](https://about.gitlab.com/2019/04/22/gitlab-11-10-released/#scoped-labels) feature of GitLab EE as a first example.

### Identifying the DevOps stage

The GitLab QA _e2e_ tests are organized by the different [stages in the DevOps lifecycle](https://about.gitlab.com/stages-devops-lifecycle/), and so, if you are creating tests for issue creation, for instance, you would locate the spec files under the `qa/qa/specs/features/browser_ui/2_plan/` directory since issue creation is part of the Plan stage, and in case of a test for listing merged merged requests (MRs), the should go under the `qa/qa/specs/features/browser_ui/3_create/` directory since issue is a feature from the Create stage.

> There may be sub-directories inside of each of the stages direcotories, for different features. For example: `.../2_plan/ee_epics/` and `.../2_plan/issues/`.

Now, let's say we want to create tests for the [scoped labels](https://about.gitlab.com/2019/04/22/gitlab-11-10-released/#scoped-labels) feature, available on GitLab EE (this feature is part of the Plan stage.)

Since there is no specific directory for this feature, we could create a sub-directory for it.

Under `.../2_plan/` create a sub-directory called `scoped_labels/`.

### The test skeleton

Inside the just created sub-directory, create a file describing the test suite (e.g., `editing_scoped_lables_spec.rb`.)

#### The `describe` statement

Every test suite starts with a `describe` statement, and it looks like this:

```ruby
module QA
  context 'Plan' do
    describe 'Editing scoped labels properties on issues' do
    end
  end
end
```

The `describe` statement receives a string that briefly describes the test suite

> Note that the test suite is a module from `QA`, and that its context is the Plan stage.

#### The `it` statements

Every test suite is composed by at least one `it` statement, and a good way to start writing _e2e_ tests is by typing test cases descriptions as `it` statements. Take a look at the below example:

```ruby
module QA
  context 'Plan' do
    describe 'Editing scoped labels properties on issues' do
      it 'keeps the latest scoped label when adding a label with the same key of an existing one, but with a different value' do
      end

      it 'keeps both scoped label when adding a label with a different key' do
      end
    end
  end
end
```

> It was hard to find a short description for the first test. Ideas are welcome!

### Test cases v1

TBD.

### Test cases v2 - Page Objects

TBD.

### Test cases v3 - Resources

TBD.