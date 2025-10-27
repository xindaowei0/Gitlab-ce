import { GlButton } from '@gitlab/ui';
import { nextTick } from 'vue';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import { stubComponent, RENDER_ALL_SLOTS_TEMPLATE } from 'helpers/stub_component';
import IncidentsList from '~/incidents/components/incidents_list.vue';
import IssuableList from '~/vue_shared/issuable/list/components/issuable_list_root.vue';
import {
  I18N,
  trackIncidentCreateNewOptions,
  trackIncidentListViewsOptions,
} from '~/incidents/constants';
import { visitUrl, joinPaths, mergeUrlParams } from '~/lib/utils/url_utility';
import SeverityToken from '~/sidebar/components/severity/severity.vue';
import Tracking from '~/tracking';
import TimeAgoTooltip from '~/vue_shared/components/time_ago_tooltip.vue';
import mockIncidents from '../mocks/incidents.json';

jest.mock('~/lib/utils/url_utility', () => ({
  visitUrl: jest.fn().mockName('visitUrlMock'),
  joinPaths: jest.requireActual('~/lib/utils/url_utility').joinPaths,
  mergeUrlParams: jest.fn(),
  setUrlParams: jest.fn(),
  updateHistory: jest.fn(),
}));
jest.mock('~/tracking');

describe('Incidents List', () => {
  let wrapper;
  const newIssuePath = 'namespace/project/-/issues/new';
  const emptyListSvgPath = '/assets/empty.svg';
  const incidentTemplateName = 'incident';
  const incidentType = 'incident';
  const incidentsCount = {
    opened: 24,
    closed: 10,
    all: 26,
  };

  const findIssuableList = () => wrapper.findComponent(IssuableList);
  const findCreateIncidentBtn = () => wrapper.findByTestId('create-incident-button');

  function mountComponent({ data = {}, loading = false, provide = {} } = {}) {
    wrapper = mountExtended(IncidentsList, {
      data() {
        return {
          incidents: [],
          incidentsCount: {},
          ...data,
        };
      },
      mocks: {
        $apollo: {
          queries: {
            incidents: {
              loading,
            },
          },
        },
      },
      provide: {
        projectPath: '/project/path',
        newIssuePath,
        incidentTemplateName,
        incidentType,
        issuePath: '/project/issues',
        publishedAvailable: true,
        emptyListSvgPath,
        textQuery: '',
        authorUsernameQuery: '',
        assigneeUsernameQuery: '',
        slaFeatureAvailable: true,
        canCreateIncident: true,
        ...provide,
      },
      stubs: {
        GlButton: true,
        ServiceLevelAgreementCell: true,
        IssuableList: stubComponent(IssuableList, {
          template: RENDER_ALL_SLOTS_TEMPLATE,
        }),
      },
    });
  }

  it('shows the loading state', () => {
    mountComponent({
      loading: true,
    });
    expect(findIssuableList().props('issuablesLoading')).toBe(true);
  });

  describe('empty state', () => {
    const {
      emptyState: { title, emptyClosedTabTitle, description, cannotCreateIncidentDescription },
    } = I18N;

    it.each`
      statusFilter | all  | closed | expectedTitle          | canCreateIncident | expectedDescription
      ${'all'}     | ${2} | ${1}   | ${title}               | ${true}           | ${description}
      ${'open'}    | ${2} | ${0}   | ${title}               | ${true}           | ${description}
      ${'closed'}  | ${0} | ${0}   | ${title}               | ${true}           | ${description}
      ${'closed'}  | ${2} | ${0}   | ${emptyClosedTabTitle} | ${true}           | ${undefined}
      ${'all'}     | ${2} | ${1}   | ${title}               | ${false}          | ${cannotCreateIncidentDescription}
    `(
      `when active tab is $statusFilter and there are $all incidents in total and $closed closed incidents, the empty state
      has title: $expectedTitle and description: $expectedDescription`,
      ({ statusFilter, all, closed, expectedTitle, expectedDescription, canCreateIncident }) => {
        mountComponent({
          data: { incidents: { list: [] }, incidentsCount: { all, closed }, state: statusFilter },
          provide: { canCreateIncident },
          loading: false,
        });
        // Empty state is now handled by IssuableList component
        expect(findIssuableList().props('issuables')).toEqual([]);
      },
    );
  });

  it('shows error state', () => {
    mountComponent({
      data: { incidents: { list: [] }, incidentsCount: { all: 0 }, errored: true },
      loading: false,
    });
    expect(findIssuableList().props('error')).toBe(I18N.errorMsg);
  });

  describe('Incident Management list', () => {
    beforeEach(() => {
      mountComponent({
        data: { incidents: { list: mockIncidents }, incidentsCount },
        loading: false,
      });
    });

    it('renders IssuableList with correct props', () => {
      const issuableList = findIssuableList();
      expect(issuableList.props()).toMatchObject({
        namespace: '/project/path',
        fullPath: '/project/path',
        recentSearchesStorageKey: 'incidents',
        issuables: mockIncidents,
        issuablesLoading: false,
        useKeysetPagination: true,
      });
    });

    it('passes search tokens to IssuableList', () => {
      const issuableList = findIssuableList();
      const searchTokens = issuableList.props('searchTokens');

      expect(searchTokens).toEqual(
        expect.arrayContaining([
          expect.objectContaining({ type: 'author' }),
          expect.objectContaining({ type: 'assignee' }),
        ]),
      );
    });

    it('passes sort options to IssuableList', () => {
      const issuableList = findIssuableList();
      const sortOptions = issuableList.props('sortOptions');

      expect(sortOptions).toEqual(
        expect.arrayContaining([
          expect.objectContaining({ id: 'CREATED_DESC' }),
          expect.objectContaining({ id: 'SEVERITY_DESC' }),
        ]),
      );
    });
  });

  describe('Create Incident', () => {
    beforeEach(() => {
      mountComponent({
        data: { incidents: { list: mockIncidents }, incidentsCount: {} },
        loading: false,
      });
    });

    it('shows the button linking to new incidents page with pre-filled incident template when clicked', () => {
      expect(findCreateIncidentBtn().exists()).toBe(true);
      findCreateIncidentBtn().trigger('click');
      expect(mergeUrlParams).toHaveBeenCalledWith(
        { issuable_template: incidentTemplateName, 'issue[issue_type]': incidentType },
        newIssuePath,
      );
    });

    it('shows the button linking to new incidents page with work items view', () => {
      mountComponent({
        data: { incidents: { list: mockIncidents }, incidentsCount: {} },
        provide: { glFeatures: { workItemViewForIssues: true } },
        loading: false,
      });

      expect(findCreateIncidentBtn().exists()).toBe(true);
      findCreateIncidentBtn().trigger('click');
      expect(mergeUrlParams).toHaveBeenCalledWith(
        { issuable_template: incidentTemplateName, type: incidentType.toUpperCase() },
        newIssuePath,
      );
    });

    it('sets button loading on click', async () => {
      findCreateIncidentBtn().vm.$emit('click');
      await nextTick();
      expect(findCreateIncidentBtn().attributes('loading')).toBe('true');
    });

    it("doesn't show the button when list is empty", () => {
      mountComponent({
        data: { incidents: { list: [] }, incidentsCount: {} },
        loading: false,
      });
      expect(findCreateIncidentBtn().exists()).toBe(false);
    });

    it("doesn't show the button when user does not have incident creation permissions", () => {
      mountComponent({
        data: { incidents: { list: mockIncidents }, incidentsCount: {} },
        provide: { canCreateIncident: false },
        loading: false,
      });
      expect(findCreateIncidentBtn().exists()).toBe(false);
    });

    it('should track create new incident button', async () => {
      findCreateIncidentBtn().vm.$emit('click');
      await nextTick();
      expect(Tracking.event).toHaveBeenCalled();
    });
  });

  describe('sorting the incident list', () => {
    beforeEach(() => {
      mountComponent({
        data: { incidents: { list: mockIncidents }, incidentsCount },
        loading: false,
      });
    });

    it('handles sort event from IssuableList', async () => {
      const issuableList = findIssuableList();

      issuableList.vm.$emit('sort', 'SEVERITY_DESC');
      await nextTick();

      expect(wrapper.vm.sortKey).toBe('SEVERITY_DESC');
    });

    it('handles click-tab event from IssuableList', async () => {
      const issuableList = findIssuableList();

      issuableList.vm.$emit('click-tab', 'closed');
      await nextTick();

      expect(wrapper.vm.state).toBe('closed');
    });
  });

  describe('Snowplow tracking', () => {
    beforeEach(() => {
      mountComponent({
        data: { incidents: { list: mockIncidents }, incidentsCount: {} },
        loading: false,
      });
    });

    it('should track incident creation events', async () => {
      findCreateIncidentBtn().vm.$emit('click');
      await nextTick();
      const { category, action } = trackIncidentCreateNewOptions;
      expect(Tracking.event).toHaveBeenCalledWith(category, action);
    });
  });
});
