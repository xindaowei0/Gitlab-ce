<script>
import Icon from '~/vue_shared/components/icon.vue';

export default {
  components: {
    Icon,
  },
  props: {
    name: {
      type: String,
      required: true,
    },
    showPanels: {
      type: Boolean,
      required: false,
      default: true,
    },
    collapseGroup: {
      type: Boolean,
      required: true,
    },
  },
  data() {
    return {
      isCollapsed: true,
    };
  },
  computed:{
    caretIcon() {
      return this.isCollapsed ? 'angle-right' : 'angle-down';
    },
  },
  methods: {
    collapse() {
      this.isCollapsed = !this.isCollapsed;
    }
  },
};
</script>

<template>
  <div v-if="showPanels" class="card prometheus-panel">
    <div class="card-header d-flex align-items-center">
      <h4 class="flex-grow-1">{{ name }}</h4>
      <a role="button" @click="collapse">
        <icon :size="16" :aria-label="__(`Collapse`)" :name="caretIcon" />
      </a>
    </div>
    <div v-if="collapseGroup" v-show="collapseGroup && isCollapsed" class="card-body prometheus-graph-group"><slot></slot></div>
  </div>
  <div v-else class="prometheus-graph-group"><slot></slot></div>
</template>
