import Vuex from 'vuex';
import { createLocalVue, mount } from '@vue/test-utils';
import MockAdapter from 'axios-mock-adapter';
import axios from '~/lib/utils/axios_utils';
import createStore from '~/import_projects/store';
import importProjectsTable from '~/import_projects/components/import_projects_table.vue';
import STATUS_MAP from '~/import_projects/constants';

describe('ImportProjectsTable', () => {
  let vm;
  let mock;
  const reposPath = '/repos-path';
  const jobsPath = '/jobs-path';
  const importPath = '/import-path';
  const providerTitle = 'THE PROVIDER';
  const providerRepo = { id: 10, sanitizedName: 'sanitizedName', fullName: 'fullName' };
  const importedProject = {
    id: 1,
    fullPath: 'fullPath',
    importStatus: 'started',
    providerLink: 'providerLink',
    importSource: 'importSource',
  };

  function mountComponent() {
    const localVue = createLocalVue();
    localVue.use(Vuex);

    const store = createStore();
    store._actions.fetchJobs = jest.fn();
    store.dispatch('setInitialData', { reposPath, jobsPath });

    const component = mount(importProjectsTable, {
      localVue,
      store,
      propsData: {
        providerTitle,
      },
      sync: false,
    });
    vm = component.vm;
  }

  beforeEach(() => {
    mock = new MockAdapter(axios);
  });

  afterEach(() => {
    vm.$destroy();
    mock.restore();
  });

  it('renders a loading icon whilst repos are loading', () => {
    mock.onGet(reposPath).replyOnce(() => new Promise());

    mountComponent();

    return vm.$nextTick().then(() => {
      expect(vm.$el.querySelector('.js-loading-button-icon')).not.toBeNull();
    });
  });

  it('renders a table with imported projects and provider repos', () => {
    const response = {
      importedProjects: [importedProject],
      providerRepos: [providerRepo],
      namespaces: [{ path: 'path' }],
    };
    mock.onGet(reposPath).replyOnce(200, response);

    mountComponent();

    vm.$store.dispatch('receiveReposSuccess', response);

    return vm.$nextTick().then(() => {
      expect(vm.$el.querySelector('.js-loading-button-icon')).toBeNull();
      expect(vm.$el.querySelector('.table')).not.toBeNull();
      expect(vm.$el.querySelector('.import-jobs-from-col').innerText).toMatch(`From ${providerTitle}`);

      expect(vm.$el.querySelector('.js-imported-project')).not.toBeNull();
      expect(vm.$el.querySelector('.js-provider-repo')).not.toBeNull();
    });
  });

  it('renders an empty state if there are no imported projects or provider repos', () => {
    const response = {
      importedProjects: [],
      providerRepos: [],
      namespaces: [],
    };
    mock.onGet(reposPath).replyOnce(200, response);

    mountComponent();

    vm.$store.dispatch('receiveReposSuccess', response);

    return vm.$nextTick().then(() => {
      expect(vm.$el.querySelector('.js-loading-button-icon')).toBeNull();
      expect(vm.$el.querySelector('.table')).toBeNull();
      expect(vm.$el.innerText).toMatch(`No ${providerTitle} repositories available to import`);
    });
  });

  it('shows loading spinner when bulk import button is clicked', () => {
    const response = {
      importedProjects: [],
      providerRepos: [providerRepo],
      namespaces: [{ path: 'path' }],
    };
    mock.onGet(reposPath).replyOnce(200, response);
    mock.onPost(importPath).replyOnce(200, importedProject);

    mountComponent();

    vm.$store.dispatch('receiveReposSuccess', response);

    return vm
      .$nextTick()
      .then(() => {
        expect(vm.$el.querySelector('.js-imported-project')).toBeNull();
        expect(vm.$el.querySelector('.js-provider-repo')).not.toBeNull();

        vm.$el.querySelector('.js-import-all').click();
      })
      .then(() => vm.$nextTick())
      .then(() => {
        expect(vm.$el.querySelector('.js-import-all .js-loading-button-icon')).not.toBeNull();
      });
  });

  it('imports provider repos if bulk import button is clicked', () => {
    const response = {
      importedProjects: [],
      providerRepos: [providerRepo],
      namespaces: [{ path: 'path' }],
    };
    mock.onGet(reposPath).replyOnce(200, response);
    mock.onPost(importPath).replyOnce(200, importedProject);

    mountComponent();

    vm.$store.dispatch('receiveReposSuccess', response);

    return vm
      .$nextTick()
      .then(() => {
        expect(vm.$el.querySelector('.js-imported-project')).toBeNull();
        expect(vm.$el.querySelector('.js-provider-repo')).not.toBeNull();

        vm.$store.dispatch('receiveImportSuccess', { importedProject, repoId: providerRepo.id });
      })
      .then(() => vm.$nextTick())
      .then(() => {
        expect(vm.$el.querySelector('.js-imported-project')).not.toBeNull();
        expect(vm.$el.querySelector('.js-provider-repo')).toBeNull();
      });
  });

  it('polls to update the status of imported projects', () => {
    const response = {
      importedProjects: [importedProject],
      providerRepos: [],
      namespaces: [{ path: 'path' }],
    };
    const updatedProjects = [
      {
        id: importedProject.id,
        importStatus: 'finished',
      },
    ];
    mock.onGet(reposPath).replyOnce(200, response);
    mock.onGet(jobsPath).reply(200, updatedProjects);

    mountComponent();

    vm.$store.dispatch('receiveReposSuccess', response);

    return vm.$nextTick()
      .then(() => {
        const statusObject = STATUS_MAP[importedProject.importStatus];

        expect(vm.$el.querySelector('.js-imported-project')).not.toBeNull();
        expect(vm.$el.querySelector(`.${statusObject.textClass}`).textContent).toMatch(
          statusObject.text,
        );

        expect(vm.$el.querySelector(`.ic-status_${statusObject.icon}`)).not.toBeNull();

        vm.$store.dispatch('receiveJobsSuccess', updatedProjects);
      })
      .then(() => vm.$nextTick())
      .then(() => {
        const statusObject = STATUS_MAP[updatedProjects[0].importStatus];

        expect(vm.$el.querySelector('.js-imported-project')).not.toBeNull();
        expect(vm.$el.querySelector(`.${statusObject.textClass}`).textContent).toMatch(
          statusObject.text,
        );

        expect(vm.$el.querySelector(`.ic-status_${statusObject.icon}`)).not.toBeNull();
      });
  });
});
