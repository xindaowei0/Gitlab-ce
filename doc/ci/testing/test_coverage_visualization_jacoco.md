---
stage: Verify
group: Pipeline Execution
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
---

# Jacoco Coverage Report

**Status: Beta**

For Jacoco coverage reports to work, you have to provide a properly formatted [Jacoco XML](https://www.jacoco.org/jacoco/trunk/coverage/jacoco.xml)
that provides `<line>` coverage. Line coverage information is provided [here](https://www.eclemma.org/jacoco/trunk/doc/counters.html).

## Configuration

To configure your pipeline to generate the coverage reports, you need to specify it on your `.gitlab-ci.yml`.

Below is an example configuration:

```yaml
test-jdk11:
  stage: test
  image: maven:3.6.3-jdk-11
  script:
    - mvn $MAVEN_CLI_OPTS clean org.jacoco:jacoco-maven-plugin:prepare-agent test jacoco:report
  artifacts:
    reports:
      coverage_report:
        coverage_format: jacoco
        path: target/site/jacoco/jacoco.xml
```

Your `script:` needs to generate a Jacoco coverage report and `path:` should point to the generated report.

## Limitations

This needs to be written extensively

- Same relative file paths in 1 report
- 1 report per job
- Branch Pipelines new MR coming, changes might appear but not necessarily correct


