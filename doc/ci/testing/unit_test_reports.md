---
stage: Verify
group: Pipeline Execution
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
title: Unit test reports
---

{{< details >}}

- Tier: Free, Premium, Ultimate
- Offering: GitLab.com, GitLab Self-Managed, GitLab Dedicated

{{< /details >}}

Unit test reports display test results directly in merge requests and pipeline details,
so you can identify failures without searching through job logs.

Use unit test reports when you want to:

- See test failures immediately in merge requests.
- Compare test results between branches.
- Debug failing tests with error details and screenshots.
- Track test failure patterns over time.

Unit test reports require the JUnit XML format and do not affect job status.
To make a job fail when tests fail, your job's [script](../yaml/_index.md#script) must exit with a non-zero status.

GitLab Runner uploads your test results in [JUnit XML format](https://www.ibm.com/docs/en/developer-for-zos/16.0?topic=formats-junit-xml-format)
as [artifacts](../yaml/artifacts_reports.md#artifactsreportsjunit).
When you go to a merge request, your test results are compared between the source branch (head) and target branch (base) to show what changed.

## File format and size limits

Unit test reports must use JUnit XML format with specific requirements to ensure proper parsing and display.

Your test report files must:

- Use JUnit XML format with `.xml` file extension.
- Have unique test names and classes within each file.
- Be smaller than 30 MB per individual file.
- Have a total size under 100 MB for all JUnit files in a job.

If you have duplicate test names, the first test is used and others with the same name are ignored.

For test case limits, see [Maximum test cases per unit test report](../../user/gitlab_com/_index.md#cicd).

## Test parsing

The parsing process:

- Processes standard JUnit XML elements and attributes.
- Skips very [large XML nodes](https://nokogiri.org/tutorials/parsing_an_html_xml_document.html#parse-options) without parsing them.
- Shows parsing errors as indicators next to job names.
- For [grouped jobs](../jobs/_index.md#group-similar-jobs-together-in-pipeline-views), displays only the first error from the group.

![Test Reports With Errors](img/pipelines_junit_test_report_with_errors_v13_10.png)

## Test result types

Your test results are compared between branches to show what changed:

- Newly failed tests: Tests that passed on the target branch but failed on your branch.
- Newly encountered errors: Tests that passed on the target branch but had errors on your branch.
- Existing failures: Tests that failed on both branches.
- Resolved failures: Tests that failed on the target branch but passed on your branch.

If branches cannot be compared (for example, no target branch data), only failed tests from your branch are shown.

For tests that failed in your default branch within the last 14 days,
you see a message like `Failed {n} time(s) in {default_branch} in the last 14 days`.
This includes failed tests from completed pipelines, but not [blocked pipelines](../jobs/job_control.md#types-of-manual-jobs).

Support for blocked pipelines is proposed in [issue 431265](https://gitlab.com/gitlab-org/gitlab/-/issues/431265).

## Configure unit test reports

Configure unit test reports to display test results in merge requests and pipelines.

Prerequisites:

- You must have a job that generates JUnit format XML test reports.

To configure unit test reports:

1. In your `.gitlab-ci.yml` file, add
   [`artifacts:reports:junit`](../yaml/artifacts_reports.md#artifactsreportsjunit) to your test job.
1. Specify the path to your XML test report files.
1. Optional. To make report files browsable, include them with [`artifacts:paths`](../yaml/_index.md#artifactspaths).
1. Optional. To upload reports even when jobs fail, use [`artifacts:when:always`](../yaml/_index.md#artifactswhen).

Example configuration for Ruby:

```yaml
ruby:
  stage: test
  script:
    - bundle install
    - bundle exec rspec --format progress --format RspecJunitFormatter --out rspec.xml
  artifacts:
    when: always
    paths:
      - rspec.xml
    reports:
      junit: rspec.xml
```

The **Test summary** panel appears in your merge requests,
and test results appear in the **Tests** tab of pipeline details.

## View test results in merge requests

View detailed information about test failures in merge requests.

To view test failure details:

1. In a merge request, go to the **Test summary** panel.
1. Select a test name.

The summary shows execution time and error output for the selected test.

![Test Reports Widget](img/junit_test_report_v13_9.png)

### Copy failed test names

{{< history >}}

- [Introduced](https://gitlab.com/gitlab-org/gitlab/-/merge_requests/91552) in GitLab 15.2.

{{< /history >}}

Copy test names to rerun them locally for debugging.

Prerequisites:

- Your JUnit report must include `<file>` attributes for failed tests.

To copy all failed test names:

1. In the **Test summary** panel, select **Copy failed tests**.

The failed tests are copied as a space-separated string.

To copy a single failed test name:

1. Expand the **Test summary** panel by selecting **Show test summary details** ({{< icon name="chevron-lg-down" >}}).
1. Select the test you want to copy.
1. Select **Copy test name to rerun locally** ({{< icon name="copy-to-clipboard" >}}).

The test name is copied to your clipboard.

## View test results in pipelines

View all test suites and cases in pipeline details.

To view pipeline test results:

1. Go to your pipeline details page.
1. Select the **Tests** tab.
1. Select any test suite to see individual test cases.

![Test Reports Widget](img/pipelines_junit_test_report_v13_10.png)

You can also retrieve test reports with the [Pipelines API](../../api/pipelines.md#get-a-pipelines-test-report).

## Add screenshots to test reports

Add screenshots to test reports to help debug test failures.

Prerequisites:

- Screenshot files must be uploaded as [artifacts](../yaml/artifacts_reports.md#artifactsreportsjunit).
- Your job should use [`artifacts:when: always`](../yaml/_index.md#artifactswhen) to upload screenshots when tests fail.

To add screenshots to test reports:

1. In your JUnit XML file, add attachment tags with screenshot paths relative to `$CI_PROJECT_DIR`:

   ```xml
   <testcase time="1.00" name="Test">
     <system-out>[[ATTACHMENT|/path/to/some/file]]</system-out>
   </testcase>
   ```

1. Configure your job to upload the screenshots as artifacts.
1. Run your pipeline.

Screenshots appear as links in the pipeline test report.

![A failed unit test report with test details and screenshot attachment](img/unit_test_report_screenshot_v13_12.png)

## Troubleshooting

### Test report appears empty

You might see an empty **Test summary** panel in merge requests.

This issue occurs when:

- Report artifacts have expired.
- JUnit files exceed size limits.

To resolve this issue, set a longer [`expire_in`](../yaml/_index.md#artifactsexpire_in) value for the report artifact,
or run a new pipeline to generate a new report.

If JUnit files exceed size limits, ensure individual JUnit files are less than 30 MB
and the total JUnit size for the job is less than 100 MB.

Support for custom limits is proposed in [epic 16374](https://gitlab.com/groups/gitlab-org/-/epics/16374).

### Test results are missing

You might see fewer test results than expected in your reports.

This issue occurs when you have duplicate test names in your JUnit XML file.
The first test with each name is used and duplicates are ignored.

To resolve this issue, ensure all test names and classes are unique.

### No test reports appear in merge requests

You might not see the **Test summary** panel at all in merge requests.

This issue occurs when the target branch has no test data for comparison.

To resolve this issue, run a pipeline on your target branch to generate baseline test data.
