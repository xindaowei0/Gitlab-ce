<script>
import PageHeading from '~/vue_shared/components/page_heading.vue';
import FileIcon from '~/vue_shared/components/file_icon.vue';

export default {
  name: 'RepositoryHeader',
  components: {
    PageHeading,
    FileIcon,
  },
  props: {
    isRepositoryTree: {
      type: Boolean,
      required: false,
      default: true,
    },
    filename: {
      type: String,
      required: false,
      default: '',
    },
  },
  computed: {
    iconName() {
      return this.isRepositoryTree ? 'folder-open' : this.filename;
    },
  },
};
</script>

<template>
  <page-heading>
    <template #heading>
      <file-icon
        :file-name="filename"
        :folder="isRepositoryTree"
        aria-hidden="true"
        css-classes="gl-mr-3 gl-mt-3"
      />gitlab
    </template>
  </page-heading>
</template>
