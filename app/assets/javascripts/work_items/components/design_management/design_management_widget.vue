<script>
import { GlAlert } from '@gitlab/ui';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import { __ } from '~/locale';
import { TYPENAME_DESIGN_VERSION } from '~/graphql_shared/constants';
import { convertToGraphQLId } from '~/graphql_shared/utils';
import { findDesignWidget } from '~/work_items/utils';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import { designArchiveError } from './constants';
import { updateStoreAfterDesignsArchive } from './cache_updates';

import getWorkItemDesignListQuery from './graphql/design_collection.query.graphql';
import archiveDesignMutation from './graphql/archive_design.mutation.graphql';
import Design from './design_item.vue';
import DesignVersionDropdown from './design_version_dropdown.vue';
import ArchiveDesignButton from './archive_design_button.vue';

export default {
  components: {
    GlAlert,
    Design,
    DesignVersionDropdown,
    ArchiveDesignButton,
    CrudComponent,
  },
  inject: ['fullPath'],
  props: {
    workItemId: {
      type: String,
      required: false,
      default: '',
    },
    workItemIid: {
      type: String,
      required: false,
      default: null,
    },
    uploadError: {
      type: String,
      required: false,
      default: null,
    },
  },
  apollo: {
    designCollection: {
      query: getWorkItemDesignListQuery,
      variables() {
        return {
          id: this.workItemId,
          atVersion: this.designsVersion,
        };
      },
      update(data) {
        const designWidget = findDesignWidget(data.workItem.widgets);
        if (designWidget.designCollection === null) {
          return null;
        }
        const { copyState } = designWidget.designCollection;
        const designNodes = designWidget.designCollection.designs.nodes;
        const versionNodes = designWidget.designCollection.versions.nodes;
        return {
          designs: designNodes,
          copyState,
          versions: versionNodes,
        };
      },
      skip() {
        return !this.workItemId;
      },
      error() {
        this.error = this.$options.i18n.designLoadingError;
      },
    },
  },
  data() {
    return {
      designCollection: null,
      error: null,
      selectedDesigns: [],
    };
  },
  computed: {
    designs() {
      return this.designCollection?.designs || [];
    },
    allVersions() {
      return this.designCollection?.versions || [];
    },
    hasDesigns() {
      return this.designs.length > 0;
    },
    hasSelectedDesigns() {
      return this.selectedDesigns.length > 0;
    },
    hasValidVersion() {
      return (
        this.$route.query.version &&
        this.allVersions &&
        this.allVersions.some((version) => version.id.endsWith(this.$route.query.version))
      );
    },
    designsVersion() {
      return this.hasValidVersion
        ? convertToGraphQLId(TYPENAME_DESIGN_VERSION, this.$route.query.version)
        : null;
    },
    projectQueryBody() {
      return {
        query: getWorkItemDesignListQuery,
        variables: { id: this.workItem.id, atVersion: null },
      };
    },
  },
  methods: {
    dismissError() {
      this.error = undefined;
      this.$emit('dismissError');
    },
    isDesignSelected(filename) {
      return this.selectedDesigns.includes(filename);
    },
    changeSelectedDesigns(filename) {
      if (this.isDesignSelected(filename)) {
        this.selectedDesigns = this.selectedDesigns.filter((design) => design !== filename);
      } else {
        this.selectedDesigns.push(filename);
      }
    },
    async onArchiveDesign() {
      try {
        await this.$apollo.mutate({
          mutation: archiveDesignMutation,
          variables: {
            filenames: this.selectedDesigns,
            projectPath: this.fullPath,
            iid: this.workItemIid,
          },
          update: this.afterArchiveDesign,
        });
      } catch (error) {
        this.error = designArchiveError(this.selectedDesigns.length);
        Sentry.captureException(error);
      }
    },
    afterArchiveDesign(store, { data: { designManagementDelete } }) {
      updateStoreAfterDesignsArchive(
        store,
        designManagementDelete,
        this.projectQueryBody,
        this.selectedDesigns,
      );
    },
  },
  i18n: {
    designLoadingError: __('An error occurred while loading designs. Please try again.'),
    designArchiveError: __('An error occurred while rchiving designs. Please try again.'),
  },
};
</script>

<template>
  <crud-component
    v-if="hasDesigns"
    anchor-name="designs"
    :title="s__('DesignManagement|Designs')"
    data-testid="designs-root"
    class="gl-mt-5"
    is-collapsible
  >
    <template #count>
      <design-version-dropdown :all-versions="allVersions" />
    </template>

    <template #actions>
      <archive-design-button
        :is-deleting="loading"
        button-variant="default"
        button-size="small"
        data-testid="archive-button"
        :loading="loading"
        :has-selected-designs="hasSelectedDesigns"
        @archive-selected-designs="onArchiveDesign"
      >
        {{ s__('DesignManagement|Archive selected') }}
      </archive-design-button>
    </template>

    <template #default>
      <gl-alert v-if="error || uploadError" variant="danger" @dismiss="dismissError()">
        {{ error || uploadError }}
      </gl-alert>

      <ol class="list-unstyled row -gl-my-1 gl-flex gl-gap-y-5 gl-p-3">
        <li
          v-for="design in designs"
          :key="design.id"
          class="col-md-6 col-lg-3 js-design-tile gl-bg-transparent gl-px-3 gl-shadow-none"
        >
          <design
            v-bind="design"
            class="gl-bg-default"
            :is-uploading="false"
            :work-item-iid="workItemIid"
          />

          <input
            :checked="isDesignSelected(design.filename)"
            type="checkbox"
            class="design-checkbox gl-absolute gl-left-5 gl-top-4 gl-ml-2"
            data-testid="design-checkbox"
            :aria-label="__(`Select the design`)"
            :data-qa-design="design.filename"
            @change="changeSelectedDesigns(design.filename)"
          />
        </li>
      </ol>
      <router-view :key="$route.fullPath" :all-designs="designs" />
    </template>
  </crud-component>
</template>
