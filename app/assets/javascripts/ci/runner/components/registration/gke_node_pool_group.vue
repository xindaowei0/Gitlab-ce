<script>
import { GlLink, GlSprintf, GlIcon } from '@gitlab/ui';
import { __ } from '~/locale';
import GoogleCloudFieldGroup from '~/ci/runner/components/registration/google_cloud_field_group.vue';
import GoogleCloudLearnMoreLink from '~/ci/runner/components/registration/google_cloud_learn_more_link.vue';
import HelpPopover from '~/vue_shared/components/help_popover.vue';

const GC_IMAGE_TYPE_PATTERN = /^[a-z]+-[a-z]+\d+$/;
const GC_MACHINE_TYPE_PATTERN = /^[a-z]([-a-z0-9]*[a-z0-9])?$/;
const GC_NODE_COUNT_PATTERN = /\d+$/;
const GC_NAME_PATTERN = /^[a-z][a-z0-9-]{4,28}[a-z0-9]$/;

export default {
  name: 'GkeNodePool',
  GC_IMAGE_TYPE_PATTERN,
  GC_MACHINE_TYPE_PATTERN,
  GC_NODE_COUNT_PATTERN,
  GC_NAME_PATTERN,
  components: {
    GoogleCloudFieldGroup,
    GoogleCloudLearnMoreLink,
    GlIcon,
    GlLink,
    GlSprintf,
    HelpPopover,
  },
  data() {
    return {
      imageType: '',
      machineType: '',
      nodeCount: '',
      nodePoolName: '',
    };
  },
  links: {
    imageTypes: 'https://cloud.google.com/kubernetes-engine/docs/concepts/node-images',
    machineTypes: 'https://cloud.google.com/compute/docs/machine-resource',
    n2dMachineTypesLink:
      'https://cloud.google.com/compute/docs/general-purpose-machines#n2d_machine_types',
    nodeCount: 'https://cloud.google.com/kubernetes-engine/docs/concepts/plan-node-sizes',
  },
  i18n: {
    externalLink: __('(external link)'),
  },
};
</script>
<template>
  <div>
    <google-cloud-field-group
      ref="nodePoolName"
      v-model="nodePoolName"
      name="nodePoolName"
      :invalid-feedback-if-empty="s__('Runners|Node pool name is required.')"
      :invalid-feedback-if-malformed="s__('Runners|Node pool name must have the right format.')"
      :regexp="$options.GC_NAME_PATTERN"
      data-testid="node-pool-name-input"
    >
      <template #label>
        <div>
          {{ s__('Runners|Node pool name') }}
          <help-popover :aria-label="s__('Runners|Node pool name help')">
            <p>
              {{ s__('Runners|The name of node pool') }}
            </p>
          </help-popover>
        </div>
      </template>
      <template #description>
        <gl-sprintf :message="s__('Runners|Must have the format %{format}. Example: %{example}.')">
          <!-- eslint-disable @gitlab/vue-require-i18n-strings -->
          <template #example>
            <code>my-node-pool-191923</code>
          </template>
          <!-- eslint-enable @gitlab/vue-require-i18n-strings -->
        </gl-sprintf>
      </template>
    </google-cloud-field-group>
    <google-cloud-field-group
      ref="nodeCount"
      v-model="nodeCount"
      name="nodeCount"
      :invalid-feedback-if-empty="s__('Runners|Node count is required.')"
      :invalid-feedback-if-malformed="s__('Runners|Node count must have the right format.')"
      :regexp="$options.GC_NODE_COUNT_PATTERN"
      data-testid="node-count-input"
    >
      <template #label>
        <div>
          {{ s__('Runners|Node count') }}
          <help-popover :aria-label="s__('Runners|Node count help')">
            <p>
              {{
                s__('Runners|Plan the node count size to ensure you can accomodate your workload')
              }}
            </p>
            <google-cloud-learn-more-link :href="$options.links.nodeCount" />
          </help-popover>
        </div>
      </template>
    </google-cloud-field-group>
    <google-cloud-field-group
      ref="imageType"
      v-model="imageType"
      name="imageType"
      :invalid-feedback-if-empty="s__('Runners|Image Type is required.')"
      :invalid-feedback-if-malformed="s__('Runners|Image Type must have the right format.')"
      :regexp="$options.GC_IMAGE_TYPE_PATTERN"
      data-testid="image-type-input"
    >
      <template #label>
        <div>
          {{ s__('Runners|Image Type') }}
          <help-popover :aria-label="s__('Runners|Image Type help')">
            <p>
              {{ s__('Runners|Specific Image for the Nodes in the Node Pool to use') }}
            </p>
            <google-cloud-learn-more-link :href="$options.links.imageTypes" />
          </help-popover>
        </div>
      </template>
      <template #description>
        <gl-sprintf :message="s__('Runners|Must have the format %{format}. Example: %{example}.')">
          <!-- eslint-disable @gitlab/vue-require-i18n-strings -->
          <template #format>
            <code>&lt;name&gt;_&lt;type(optional)&gt;</code>
          </template>
          <template #example>
            <code>ubuntu</code>
          </template>
          <!-- eslint-enable @gitlab/vue-require-i18n-strings -->
        </gl-sprintf>
      </template>
    </google-cloud-field-group>
    <google-cloud-field-group
      ref="machineType"
      v-model="machineType"
      name="machineType"
      :invalid-feedback-if-empty="s__('Runners|Machine type is required.')"
      :invalid-feedback-if-malformed="s__('Runners|Machine type must have the right format.')"
      :regexp="$options.GC_MACHINE_TYPE_PATTERN"
      data-testid="machine-type-input"
    >
      <template #label>
        <div>
          {{ s__('Runners|Machine type') }}
          <help-popover :aria-label="s__('Runners|Machine type help')">
            <p>
              {{
                s__(
                  'Runners|Machine type with preset amounts of virtual machines processors (vCPUs) and memory',
                )
              }}
            </p>
            <google-cloud-learn-more-link :href="$options.links.machineTypesLink" />
          </help-popover>
        </div>
      </template>
      <template #description>
        <gl-sprintf
          :message="
            s__(
              'Runners|For most CI/CD jobs, use a %{linkStart}N2D standard machine type%{linkEnd}. Must have the format %{format}. Example: %{example}.',
            )
          "
        >
          <template #link="{ content }">
            <gl-link
              :href="$options.links.n2dMachineTypesLink"
              target="_blank"
              data-testid="machine-types-link"
            >
              {{ content }}
              <gl-icon name="external-link" :aria-label="$options.i18n.externalLink" />
            </gl-link>
          </template>
          <!-- eslint-disable @gitlab/vue-require-i18n-strings -->
          <template #format>
            <code>&lt;series&gt;-&lt;type&gt;</code>
          </template>
          <template #example>
            <code>n2d-standard-2</code>
          </template>
          <!-- eslint-enable @gitlab/vue-require-i18n-strings -->
        </gl-sprintf>
      </template>
    </google-cloud-field-group>
  </div>
</template>
