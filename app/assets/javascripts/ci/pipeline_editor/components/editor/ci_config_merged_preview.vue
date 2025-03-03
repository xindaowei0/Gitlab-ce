<script>
import { GlIcon } from '@gitlab/ui';
import { uniqueId } from 'lodash';
import { s__ } from '~/locale';
import SourceEditor from '~/vue_shared/components/source_editor.vue';
import { EDITOR_READY_EVENT } from '~/editor/constants';

export default {
  i18n: {
    viewOnlyMessage: s__('Pipelines|Full configuration is view only'),
  },
  components: {
    SourceEditor,
    GlIcon,
  },
  inject: ['ciConfigPath'],
  props: {
    ciConfigData: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      editorStyle: {},
    };
  },
  computed: {
    fileGlobalId() {
      return `${this.ciConfigPath}-${uniqueId()}`;
    },
    mergedYaml() {
      return this.ciConfigData.mergedYaml;
    },
    editorOptions() {
      return {
        readOnly: true,
      };
    },
  },
  methods: {
    editorReady({ detail }) {
      const { instance } = detail;
      this.editorStyle = { height: `${instance.getScrollHeight() + 1}px` };

      instance.layout();
    },
  },
  EDITOR_READY_EVENT,
};
</script>
<template>
  <div>
    <div class="gl-flex gl-items-center">
      <gl-icon class="gl-mr-3" :size="16" name="lock" variant="subtle" />
      {{ $options.i18n.viewOnlyMessage }}
    </div>
    <div class="gl-mt-3 gl-border-1 gl-border-solid gl-border-default">
      <source-editor
        ref="editor"
        :style="editorStyle"
        :value="mergedYaml"
        :file-name="ciConfigPath"
        :file-global-id="fileGlobalId"
        :editor-options="editorOptions"
        @[$options.EDITOR_READY_EVENT]="editorReady"
        v-on="$listeners"
      />
    </div>
  </div>
</template>
