import { mountExtended } from 'helpers/vue_test_utils_helper';
import { __ } from '~/locale';
import IssuableByEmail from '~/issuable/components/issuable_by_email.vue';
import { i18n } from '~/issues/list/constants';
import EmptyStateWithoutAnyIssuesExperiment from '~/issues/list/components/empty_state_without_any_issues_experiment.vue';

describe('EmptyStateWithoutAnyIssuesExperiment component', () => {
  let wrapper;

  const defaultProps = {
    showCsvButtons: true,
    showIssuableByEmail: true,
  };

  const defaultProvide = {
    newIssuePath: 'new/issue/path',
    showNewIssueLink: true,
    showImportButton: true,
    canEdit: true,
    projectImportJiraPath: 'project/import/jira/path',
  };

  const findCreateAnIssueVideo = () => wrapper.findByTestId('create-an-issue-iframe-video');
  const findNewIssueButton = () => wrapper.findByTestId('empty-state-new-issue-btn');
  const findIssuableByEmail = () => wrapper.findComponent(IssuableByEmail);
  const findCsvImportButton = () => wrapper.findByTestId('empty-state-import-csv-btn');
  const findImportFromJiraButton = () => wrapper.findByTestId('empty-state-import-jira-btn');

  const mountComponent = ({ props = {}, provide = {} } = {}) => {
    wrapper = mountExtended(EmptyStateWithoutAnyIssuesExperiment, {
      propsData: {
        ...defaultProps,
        ...props,
      },
      provide: {
        ...defaultProvide,
        ...provide,
      },
    });
  };

  it('renders empty state', () => {
    mountComponent();

    expect(findCreateAnIssueVideo().exists()).toBe(true);
    expect(wrapper.find('h1').text()).toBe(i18n.noIssuesTitle);

    const text = wrapper.text();

    expect(text).toContain(
      __(
        'With issues you can discuss the implementation of an idea, track tasks and work status, elaborate on code implementations, and accept feature proposals, questions, support requests, or bug reports.',
      ),
    );

    expect(text).toContain(__('Learn more about issues'));
    expect(text).toContain(__('Read our documentation'));
    expect(text).toContain(__('Enable Jira integration'));
    expect(text).toContain(__('This feature is only available on paid plans.'));
  });

  describe('actions', () => {
    describe('"New issue" button', () => {
      describe('when can show the button', () => {
        it('renders', () => {
          mountComponent();

          const newIssueButton = findNewIssueButton();

          expect(newIssueButton.attributes('href')).toBe(defaultProvide.newIssuePath);
          expect(newIssueButton.props('variant')).toBe('confirm');
          expect(newIssueButton.text()).toBe(__('Create a new issue'));
        });
      });

      describe('when cannot show the button', () => {
        it('does not render', () => {
          mountComponent({ provide: { showNewIssueLink: false } });

          expect(findNewIssueButton().exists()).toBe(false);
        });
      });
    });

    describe('"Email a new issue" button', () => {
      describe('when can show the button', () => {
        it('renders', () => {
          mountComponent();

          const newIssueButton = findIssuableByEmail();

          expect(newIssueButton.props('variant')).toBe('default');
          expect(newIssueButton.text()).toBe(__('Email a new issue'));
        });
      });

      describe('when cannot show the button', () => {
        it('does not render', () => {
          mountComponent({ props: { showIssuableByEmail: false } });

          expect(findIssuableByEmail().exists()).toBe(false);
        });
      });
    });

    describe('Import buttons', () => {
      describe('when can show csv buttons', () => {
        describe('when can show import buttons', () => {
          describe('when cannot edit', () => {
            it('renders import CSV button and does not render from Jira button', () => {
              mountComponent({ provide: { canEdit: false } });

              const csvImportButton = findCsvImportButton();

              expect(csvImportButton.exists()).toBe(true);
              expect(csvImportButton.text()).toBe(__('Import CSV'));

              expect(findImportFromJiraButton().exists()).toBe(false);
            });
          });

          describe('when can edit', () => {
            it('renders import from Jira button', () => {
              mountComponent();

              const importFromJiraButton = findImportFromJiraButton();

              expect(importFromJiraButton.exists()).toBe(true);
              expect(importFromJiraButton.text()).toBe(__('Import from Jira'));

              expect(importFromJiraButton.attributes('href')).toBe(
                defaultProvide.projectImportJiraPath,
              );

              expect(findCsvImportButton().exists()).toBe(true);
            });
          });
        });

        describe('when cannot show import buttons', () => {
          it('does not render import buttons', () => {
            mountComponent({ provide: { showImportButton: false } });

            expect(findCsvImportButton().exists()).toBe(false);
            expect(findImportFromJiraButton().exists()).toBe(false);
          });
        });
      });

      describe('when cannot show csv buttons', () => {
        it('does not render import buttons', () => {
          mountComponent({ props: { showCsvButtons: false } });

          expect(findCsvImportButton().exists()).toBe(false);
          expect(findImportFromJiraButton().exists()).toBe(false);
        });
      });
    });
  });
});
