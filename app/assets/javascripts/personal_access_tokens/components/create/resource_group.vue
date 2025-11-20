<script>
import {
  GlButton,
  GlAnimatedChevronRightDownIcon,
  GlFormCheckbox,
  GlIcon,
  GlPopover,
} from '@gitlab/ui';

export default {
  name: 'ResourceGroup',
  components: { GlButton, GlAnimatedChevronRightDownIcon, GlFormCheckbox, GlIcon, GlPopover },
  model: {
    prop: 'selectedResources',
  },
  props: {
    group: {
      type: Object,
      required: true,
    },
    selectedResources: {
      type: Array,
      required: true,
    },
  },
  data() {
    return {
      isExpanded: true,
    };
  },
  computed: {
    selectedResourcesSet() {
      return new Set(this.selectedResources);
    },
    isAllResourcesSelected() {
      return this.group.resources.every(this.isResourceSelected);
    },
    isSomeResourcesSelected() {
      return !this.isAllResourcesSelected && this.group.resources.some(this.isResourceSelected);
    },
  },
  methods: {
    isResourceSelected(resource) {
      return this.selectedResourcesSet.has(resource.value);
    },
    toggleExpand() {
      this.isExpanded = !this.isExpanded;
    },
    emitToggleGroup() {
      if (this.isAllResourcesSelected) {
        this.$emit('deselect-all', this.group);
      } else {
        this.$emit('select-all', this.group);
      }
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

      <gl-form-checkbox
        :checked="isAllResourcesSelected"
        :indeterminate="isSomeResourcesSelected"
        @change="emitToggleGroup"
      />

      <gl-button
        variant="link"
        button-text-classes="gl-font-bold gl-text-black"
        @click="toggleExpand"
      >
        {{ group.name }}
      </gl-button>
    </div>

    <ul v-if="isExpanded" class="gl-mt-3 gl-list-none gl-pl-9">
      <li
        v-for="resource in group.resources"
        :key="resource.id"
        class="gl-mb-3 gl-whitespace-nowrap"
      >
        <gl-form-checkbox
          class="gl-inline"
          :checked="selectedResources.includes(resource.value)"
          @change="$emit('select', resource)"
        >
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
