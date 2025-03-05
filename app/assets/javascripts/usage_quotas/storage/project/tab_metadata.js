import { getStorageTabMetadata } from '../utils';
import { parseProjectProvideData } from './utils';

export const getProjectStorageTabMetadata = () => {
  const ProjectStorageApp = () => import('./components/project_storage_app.vue');

  return getStorageTabMetadata({
    vueComponent: ProjectStorageApp,
    parseProvideData: parseProjectProvideData,
  });
}
