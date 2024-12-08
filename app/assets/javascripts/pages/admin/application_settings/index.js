import { initSimpleApp } from '~/helpers/init_simple_app_helper';
import initVariableList from '~/ci/ci_variable_list';
import initSearchSettings from '~/search_settings';
import initSettingsPanels from '~/settings_panels';
import ExtensionsMarketplaceSettingsApp from '~/extensions_marketplace_settings/components/settings_app.vue';

initVariableList('js-instance-variables');
// Initialize expandable settings panels
initSettingsPanels();
initSearchSettings();
initSimpleApp('#js-extensions-marketplace-settings-app', ExtensionsMarketplaceSettingsApp);
