import {
  initSuperSidebar,
  initSuperSidebarToggle,
  initPageBreadcrumbs,
  getSuperSidebarData,
  initAdvancedSearchModal,
} from '~/super_sidebar/super_sidebar_bundle';

requestIdleCallback(
  () => {
    const superSidebarData = getSuperSidebarData();

    initSuperSidebar(superSidebarData);
    initSuperSidebarToggle();
    initPageBreadcrumbs();
    initAdvancedSearchModal(superSidebarData);
  },
  { timeout: 500 },
);
