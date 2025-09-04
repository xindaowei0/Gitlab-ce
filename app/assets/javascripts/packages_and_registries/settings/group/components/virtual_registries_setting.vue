<script>
import { GlToggle, GlSprintf, GlLink } from '@gitlab/ui';
import { s__ } from '~/locale';
import SettingsSection from '~/vue_shared/components/settings/settings_section.vue';
import updateVirtualRegistriesSetting from '~/packages_and_registries/settings/group/graphql/mutations/update_virtual_registries_setting.mutation.graphql';
import { updateGroupPackageSettings } from '~/packages_and_registries/settings/group/graphql/utils/cache_update';
import { updateVirtualRegistriesSettingOptimisticResponse } from '~/packages_and_registries/settings/group/graphql/utils/optimistic_responses';

export default {
  name: 'VirtualRegistriesSetting',
  components: {
    GlToggle,
    GlSprintf,
    GlLink,
    SettingsSection,
  },
  i18n: {
    virtualRegistriesSettingHeader: s__('VirtualRegistry|Virtual Registry'),
    virtualRegistriesSettingDescription: s__(
      'VirtualRegistry|Manage packages across multiple sources and streamline development workflows using virtual registries.',
    ),
    enabledVirtualRegistryLabel: s__('VirtualRegistry|Enable Virtual Registry'),
    enabledVirtualRegistryHelpText: s__(
      'VirtualRegistry|Disabling removes access. Existing registries are preserved and available again when re-enabled.',
    ),
  },
  links: {
    // TODO: Add link to docs
  },
  inject: ['groupPath', 'virtualRegistryPath'],
  props: {
    virtualRegistriesSetting: {
      type: Object,
      required: true,
    },
    isLoading: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  computed: {
    enabled: {
      get() {
        return this.virtualRegistriesSetting.enabled;
      },
      set(enabled) {
        this.updateSettings({ enabled });
      },
    },
  },
  methods: {
    mutationVariables(payload) {
      return {
        input: {
          groupPath: this.groupPath,
          ...payload,
        },
      };
    },
    async executeMutation(config, resource) {
      try {
        const { data } = await this.$apollo.mutate(config);
        if (data[resource]?.errors.length > 0) {
          throw new Error();
        } else {
          this.$emit('success');
        }
      } catch {
        this.$emit('error');
      }
    },
    async updateSettings(payload) {
      const apolloConfig = {
        mutation: updateVirtualRegistriesSetting,
        variables: this.mutationVariables(payload),
        update: updateGroupPackageSettings(this.groupPath),
        optimisticResponse: updateVirtualRegistriesSettingOptimisticResponse({
          ...this.virtualRegistriesSetting,
          ...payload,
        }),
      };

      this.executeMutation(apolloConfig, 'updateVirtualRegistriesSetting');
    },
  },
};
</script>

<template>
  <settings-section
    :heading="$options.i18n.virtualRegistriesSettingHeader"
    :description="$options.i18n.virtualRegistriesSettingDescription"
    data-testid="virtual-registries-setting-content"
  >
    <gl-toggle
      v-model="enabled"
      :disabled="isLoading"
      :label="$options.i18n.enabledVirtualRegistryLabel"
      data-testid="virtual-registries-setting-toggle"
    >
      <template #help>
        <span class="gl-inline-block gl-max-w-screen gl-hyphens-auto gl-break-words">
          <gl-sprintf :message="$options.i18n.enabledVirtualRegistryHelpText">
            <template #link="{ content }">
              <gl-link data-testid="toggle-help-link" :href="virtualRegistryPath">{{
                content
              }}</gl-link>
            </template>
          </gl-sprintf>
        </span>
      </template>
    </gl-toggle>
  </settings-section>
</template>
