<script>
import {
  GlButton,
  GlAnimatedChevronRightDownIcon,
  GlFormCheckbox,
  GlIcon,
  GlPopover,
} from '@gitlab/ui';

export default {
  name: 'PermissionCategory',
  components: { GlButton, GlAnimatedChevronRightDownIcon, GlFormCheckbox, GlIcon, GlPopover },
  props: {
    category: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      isExpanded: true,
    };
  },
  methods: {
    toggleExpand() {
      this.isExpanded = !this.isExpanded;
    },
  },
};
</script>

<template>
  <li>
    <div class="gl- gl-flex gl-items-start gl-font-bold gl-text-black">
      <gl-button :aria-expanded="isExpanded" variant="link" class="gl-mr-3" @click="toggleExpand">
        <gl-animated-chevron-right-down-icon :is-on="isExpanded" />
      </gl-button>

      <gl-form-checkbox @click.stop />

      <gl-button
        variant="link"
        button-text-classes="gl-font-bold gl-text-black"
        @click="toggleExpand"
      >
        {{ category.name }}
      </gl-button>
    </div>

    <ul v-if="isExpanded" class="gl-mt-3 gl-list-none gl-pl-9">
      <li
        v-for="resource in category.resources"
        :key="resource.value"
        class="gl-mb-3 gl-whitespace-nowrap"
      >
        <gl-form-checkbox class="gl-inline" @change="$emit('select', resource)">
          {{ resource.name }}
        </gl-form-checkbox>

        <template v-if="resource.description">
          <gl-icon :id="resource.value" name="information-o" class="gl-ml-1 gl-cursor-pointer" />
          <gl-popover :target="resource.value" triggers="focus" no-fade boundary="viewport">
            {{ resource.description }}
          </gl-popover>
        </template>
      </li>
    </ul>
  </li>
</template>
