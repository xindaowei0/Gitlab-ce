import initSettingsPanels from '~/settings_panels';
import initSearchSettings from '~/search_settings';
import { initApplicationSettingsOrganizations } from '~/application_settings';

initSettingsPanels();
initSearchSettings();
initApplicationSettingsOrganizations({ showOrganizationSelect: false });
