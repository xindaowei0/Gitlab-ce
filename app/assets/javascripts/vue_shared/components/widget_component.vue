<script>
import { GlAlert, GlLoadingIcon, GlLink, GlButton, GlTooltipDirective } from '@gitlab/ui';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import { __ } from '~/locale';

export default {
  components: {
    CrudComponent,
    GlAlert,
    GlLoadingIcon,
    GlLink,
    GlButton,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    isCollapsible: {
      type: Boolean,
      required: false,
      default: false,
    },
    isLoading: {
      type: Boolean,
      required: false,
      default: false,
    },
    error: {
      type: String,
      required: false,
      default: '',
    },
    id: {
      type: String,
      required: false,
      default: '',
    },
    title: {
      type: String,
      required: true,
    },
    description: {
      type: String,
      required: false,
      default: null,
    },
    count: {
      type: [String, Number],
      required: false,
      default: '',
    },
    icon: {
      type: String,
      required: false,
      default: null,
    },
    toggleText: {
      type: String,
      required: false,
      default: null,
    },
    toggleAriaLabel: {
      type: String,
      required: false,
      default: null,
    },
    widgetName: {
      type: String,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      collapsed: false,
      isFormVisible: false,
    };
  },
  computed: {
    checkShowContent() {
      if (this.isCollapsible && this.collapsed) {
        return false;
      }

      return true;
    },
    toggleIcon() {
      return this.collapsed ? 'chevron-lg-down' : 'chevron-lg-up';
    },
    toggleLabel() {
      return this.collapsed ? __('Expand') : __('Collapse');
    },
    collapsedState() {
      return this.collapsed ? 'false' : 'true';
    },
  },
  methods: {
    toggleCollapse() {
      this.collapsed = !this.collapsed;
    },
    hideForm() {
      this.isFormVisible = false;
      this.$refs.widgetComponent.hideForm();
    },
    showForm() {
      this.isFormVisible = true;
      this.collapsed = false;
      this.$refs.widgetComponent.showForm();
    },
    toggleForm() {
      if (this.isFormVisible) {
        this.hideForm();
      } else {
        this.showForm();
      }
    },
  },
};
</script>

<template>
  <crud-component
    :id="id"
    ref="widgetComponent"
    :title="title"
    :icon="icon"
    :count="count"
    :widget-name="widgetName"
    class="gl-mt-5"
  >
    <template #title>
      <gl-link
        v-if="id"
        class="anchor gl-absolute gl-no-underline"
        :href="`#${id}`"
        :aria-labelledby="id"
      />
      {{ title }}
      <slot name="title"></slot>
    </template>

    <template v-if="$scopedSlots.description" #description>
      <slot name="description"></slot>
    </template>

    <template v-if="$scopedSlots.actions || isCollapsible" #actions>
      <div class="gl-flex gl-items-baseline gl-gap-3" data-testid="widget-actions">
        <slot name="actions"></slot>
        <gl-button
          v-if="toggleText"
          size="small"
          :aria-label="toggleAriaLabel"
          data-testid="widget-form-toggle"
          @click="toggleForm"
          >{{ toggleText }}</gl-button
        >
      </div>
      <div
        v-if="isCollapsible"
        class="gl-border-l-1 gl-border-l-solid gl-border-default gl-pl-3 gl-h-6"
      >
        <gl-button
          v-gl-tooltip
          :title="toggleLabel"
          :icon="toggleIcon"
          category="tertiary"
          size="small"
          :aria-label="toggleLabel"
          :aria-expanded="collapsedState"
          :aria-controls="id"
          class="gl-self-start -gl-mr-2"
          data-testid="widget-collapse-toggle"
          @click="toggleCollapse"
        />
      </div>
    </template>

    <template v-if="$scopedSlots.form" #form>
      <div class="gl-contents" data-testid="widget-form">
        <slot name="form"></slot>
      </div>
    </template>

    <gl-loading-icon v-if="isLoading" size="sm" />
    <gl-alert v-else-if="error" variant="danger" @dismiss="$emit('dismissAlert')">
      {{ error }}
    </gl-alert>
    <template
      v-if="($scopedSlots.default || $scopedSlots.empty) && checkShowContent && !isLoading"
      #default
    >
      <span v-if="$scopedSlots.empty" class="gl-text-subtle" data-testid="widget-empty">
        <slot name="empty"></slot>
      </span>
      <div v-else class="gl-contents" data-testid="widget-body">
        <slot name="default"></slot>
      </div>
    </template>
  </crud-component>
</template>
