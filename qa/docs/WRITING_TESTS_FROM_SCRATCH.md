# Writing e2e tests step-by-step

In this tutorial, you will find different examples, and the steps involved, in the creation of end-to-end (_e2e_) tests for GitLab CE and GitLab EE, using GitLab-QA.

This document covers the following items:

1. Identifying the [DevOps stage](https://about.gitlab.com/stages-devops-lifecycle/) of the feature that you are going to cover with _e2e_ tests
2. Creating the skeleton of the test file (`*_spec.rb`)
3. The [MVC](https://about.gitlab.com/handbook/values/#minimum-viable-change-mvc) of the test cases logic
4. Evolving the test to use [Page Objects](./qa/page/README.md)
    - Adding testability to the application
5. Evolving the test to use resources

## The first example

We will use the [scoped labels](https://about.gitlab.com/2019/04/22/gitlab-11-10-released/#scoped-labels) feature of GitLab EE as a first example.

### 1. Identifying the DevOps stage

The GitLab QA _e2e_ tests are organized by the different [stages in the DevOps lifecycle](https://gitlab.com/gitlab-org/gitlab-ce/tree/master/qa/qa/specs/features/browser_ui), and so, if you are creating tests for issue creation, for instance, you would locate the spec files under the `qa/qa/specs/features/browser_ui/2_plan/` directory since issue creation is part of the Plan stage, and in case of a test for listing merged merge requests (MRs), the test should go under the `qa/qa/specs/features/browser_ui/3_create/` directory since issue is a feature from the Create stage.

> There may be sub-directories inside of each of the stages direcotories, for different features. For example: `.../browser_ui/2_plan/ee_epics/` and `.../browser_ui/2_plan/issues/`.

Now, let's say we want to create tests for the [scoped labels](https://about.gitlab.com/2019/04/22/gitlab-11-10-released/#scoped-labels) feature, available on GitLab EE Premium (this feature is part of the Plan stage.)

Since there is no specific directory for this feature, we could create a sub-directory for it.

Under `.../browser_ui/2_plan/`, let's create a sub-directory called `scoped_labels/`.

### 2. Test skeleton

Inside the just created sub-directory, let's create a file describing the test suite (e.g., `editing_scoped_lables_spec.rb`.)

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

> Note that the test suite is a module from `QA`, and that its `context` is the Plan stage.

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

### 3. Test cases MVC

For the MVC of our test cases, let's imagine that we already have the application in the state needed for the tests, and then let's focus in the logic of the test cases only.

To evolve the test cases drafted on step 2, let's imagine that the user is already logged in, there is already a project/repo created, there is already an issue opened for such project, the issue already has a scoped label (e.g., foo::bar), and finally, the user is already in the issue's page.

> Note: there are different approaches to create an application state for _e2e_ tests. Some of them are very time consuming and subject to failures, such as when using the GUI for all the pre-conditions of the tests. In the other hand, other approaches are more efficient, such as using fixtures or calling and API, since those don't depend on the GUI. We won't focus on this part yet, but it's good to keep it in mind!

...

### 4. Test cases using Page Objects

TBD.

### 5. Test cases using Resources

TBD.