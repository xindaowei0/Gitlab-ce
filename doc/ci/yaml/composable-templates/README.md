# Building composable templates in GitLab

CAUTION: **Warning:**
This an _alpha_ specification, and the instructions for composing templates may
change without prior notice.

The first question to answer here is "what are composable templates?" What we
mean by this is using `.gitlab-ci.yml` templates in a way that allows you
to build up a library of include files, and assemble a working CI pipeline
that requires minimal implementation detail at the project level and relies
on including functional templates to add behaviors.

As a concrete example, you may have two projects that build two different
iOS applications. By using composable templates, you could have the base
`.gitlab-ci.yml` for each project be quite simple. Each of these would just
have the minimum configuration and jobs needed that are specific to that
application (perhaps building application-specific assets, for example),
but all common tasks would be included templates that rely on consistency
in the including project to do advanced things like handle the build, the
signing, and publishing to TestFlight and then the app store simply by adding
a one line `include:` statement to your `.gitlab-ci.yml`.

Another great usage is having a library of enterprise-ready jobs that
can be reused throughout your organization. These can help ensure that common
practices are followed and implemented consistently and correctly.

# v1 Specification

In order for this to work, there must agreement on and adherence to standards for
things like which stages you can assume exist, how jobs should be named to avoid
conflicts, how environment variables are used, and so on.

What you see below is a v1 (_alpha_) specification from which we can start to
provide this agreement. In order to mature this feature, we will need more people
to implement different capabilities as composable templates, and share the results
of what works well and what needs improvement with us. Using this information
we can improve the specification here (preferably in a backwards-compatible way)
to allow for more new kinds of composable templates in the future.

## Concepts

### Stages

There are a few basic stages that composable templates are able to rely on. This
comes from the complete list of stages in the [AutoDevOps template](https://gitlab.com/gitlab-org/gitlab-ce/blob/master/lib/gitlab/ci/templates/Auto-DevOps.gitlab-ci.yml), which
we plan to make composable as well in the future, and which will give you access to
many more basic capabilities already working in your AutoDevOps pipeline. See
[gitlab-ce#47234](https://gitlab.com/gitlab-org/gitlab-ce/issues/47234) and [gitlab-ce#52679](https://gitlab.com/gitlab-org/gitlab-ce/issues/52679) for more 
information on when this is coming.

The supported stages are:

```
stages:
  - build
  - test
  - review
  - dast
  - staging
  - canary
  - production
  - incremental rollout 10%
  - incremental rollout 25%
  - incremental rollout 50%
  - incremental rollout 100%
  - performance
  - cleanup
```

### Naming

In order to prevent conflict between templates with one common job name from interfering
with each other, we recommend that you name the jobs in your template something like:

`template_name.job_name`

This will ensure that if another template has an identically named job, for example `build`,
that they do not override each other.

One interesting thing here that is not yet implemented is the possibility of intentionally
overriding behaviors in different templates. This could get quite complex, and the order
of overriding would need to be specifiable, but it is something we will consider for
the future as more advanced templates and composability becomes necessary.

### Environment variables

If your template needs environment variables to be set by the user, we advise expecting
environment variables that are not otherwise commonly set using a name that is prefixed
with the name of the template, i.e.:

`TEMPLATE_NAME.ENVIRONMENT_VARIABLE`

Of course, if you are using an environment variable that is included in GitLab, you don't 
need to recreate them for your template. If you need a variable that is very likely to be
common, for example App Store credentials for an iOS build, you can give these a more global
name. But, this should be avoided if at all possible, except in cases where there would be
unnecessary duplication.

In any case, you should ensure you implement your template with a clear error so the user
understands what happened if an expected environment variable is not set. Failing in a
confusing way will result in people having a hard time getting your template working.

### Overrides

### Vendoring Templates

Vendoring templates is possible now, thanks to [gitlab-ce#53445](https://gitlab.com/gitlab-org/gitlab-ce/issues/53445).
If you have a template that you've worked on that you think would be generally
valuable to other users of GitLab, please reach out to us to share and we can
consider it for inclusion in a future pre-bundled template library.

Although at the moment we are not offering an included library of composable 
templates, but as this feature and specification mature that is an obvious 
next step. In the meantime your ideas and submissions will help us to
improve this feature.

## Example

Imagine we have a simple `.gitlab-ci.yml` for a project:

```yml
variables:
  DOBUILD_COMMAND: "make"

stages:
  - build

include: include/dobuild.yml
```

This doesn't do much at all, but allows us to demonstrate usage of a 
composable include. If we update `include/dobuild.yml` as follows:

```yml
dobuild.build:
  stage: build
  script:
    - $DOBUILD_COMMAND
```

We haven't achieved much here yet, but what we've done is allowed a
`.gitlab-ci.yml` to call an include which defines a build step, which 
can then be shared by multiple projects.

The real power here comes if you expand upon that `dobuild.yml` to
handle steps that need to be common across all of your build steps, across
all of your projects. For example, you may run a post-build security
scan. You could implement this simultaneously in all of your projects
that are using `dobuild.yml` by adding the steps as follows:

```yml
dobuild.build:
  stage: build
  script:
    - $DOBUILD_COMMAND
    - # run security scan
```

This will take effect immediately across all projects once updated. You
can also include from a secure project where only certain individuals have
access to edit the templates.

Of course, in a real life situation things will be more complex, but
hopefully this gives a flavor of what's possible with this idea. We would
love to hear back from you on how this feature is working for you and how
we can evolve it.

## Future Direction

We have a few open issues to improve this feature over time. Please join
in the conversation in these issues, or create new ones, if you'd like to share
your feedback on how composable templates can be improved.

- [gitlab-ce#56836](https://gitlab.com/gitlab-org/gitlab-ce/issues/56836): Recursive includes
- [gitlab-ce#47234](https://gitlab.com/gitlab-org/gitlab-ce/issues/47234): Composable AutoDevOps templates
- [gitlab-ce#53307](https://gitlab.com/gitlab-org/gitlab-ce/issues/53307): CI "Snippets"
- [gitlab-ce#52679](https://gitlab.com/gitlab-org/gitlab-ce/issues/52679): Allow overriding parts of Auto-DevOps-gitlab-ci.yml without overriding the whole thing
- [gitlab-ee#8429](https://gitlab.com/gitlab-org/gitlab-ee/issues/8429): Required CI elements (i.e., enforce usage of certain templates in your organization)