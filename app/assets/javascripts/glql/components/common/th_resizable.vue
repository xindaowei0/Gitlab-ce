<script>
const findTable = (el) => {
  if (!el) return undefined;
  if (el.tagName === 'TABLE') return el;
  return findTable(el.parentElement);
};

export default {
  name: 'ThResizable',
  data() {
    return {
      initialX: 0,
      initialColumnWidth: 0,
      isResizing: false,

      columnWidth: 0,
      tableHeight: 0,
    };
  },
  computed: {
    table() {
      return findTable(this.$el);
    },
    headerStyle() {
      return (
        this.columnWidth && {
          minWidth: `${this.columnWidth}px`,
          maxWidth: `${this.columnWidth}px`,
        }
      );
    },
  },
  async mounted() {
    await this.$nextTick();

    this.table.classList.add('resizable');
    this.updateTableHeight();
  },
  methods: {
    updateTableHeight() {
      this.tableHeight = this.table.clientHeight;
    },
    onDocumentMouseMove(e) {
      this.columnWidth = this.initialColumnWidth + e.clientX - this.initialX;

      this.updateTableHeight();
    },
    onDocumentMouseUp() {
      this.isResizing = false;

      document.removeEventListener('mousemove', this.onDocumentMouseMove);
      document.removeEventListener('mouseup', this.onDocumentMouseUp);
    },
    onMouseDown(e) {
      this.isResizing = true;
      this.initialX = e.clientX;

      const styles = window.getComputedStyle(this.$el);
      this.initialColumnWidth = parseInt(styles.width, 10);

      document.addEventListener('mousemove', this.onDocumentMouseMove);
      document.addEventListener('mouseup', this.onDocumentMouseUp);
    },
  },
};
</script>
<template>
  <th :style="headerStyle">
    <slot></slot>
    <div
      class="resize-handle"
      :class="{ resizing: isResizing }"
      :style="{ height: `${tableHeight}px` }"
      @mouseover="updateTableHeight"
      @mousedown="onMouseDown"
    ></div>
  </th>
</template>
