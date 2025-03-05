import { parseNamespaceProvideData } from 'ee_else_ce/usage_quotas/storage/namespace/utils';
import { getStorageTabMetadata } from '../utils';

export const getNamespaceStorageTabMetadata = ({ customApolloProvider = null } = {}) => {
  const NamespaceStorageApp = () => import('./components/namespace_storage_app.vue');

  return getStorageTabMetadata({
    vueComponent: NamespaceStorageApp,
    parseProvideData: parseNamespaceProvideData,
    customApolloProvider,
  });
}