import { __ } from '~/locale';
import NamespaceStorageApp from './storage/components/namespace_storage_app.vue';
import { parseProvideData as parseStorageTabProvideData } from './storage/utils';

export const usageQuotasViewProvideData = {
  ...parseStorageTabProvideData(),
};

export const storageTabMetadata = {
  title: __('Storage'),
  component: NamespaceStorageApp,
};

export const usageQuotasTabsMetadata = [storageTabMetadata];
