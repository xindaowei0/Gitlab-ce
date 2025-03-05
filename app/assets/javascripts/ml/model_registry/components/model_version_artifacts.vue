<script>
import { GlButton } from '@gitlab/ui';
import { __, s__ } from '~/locale';
import ImportArtifactZone from './import_artifact_zone.vue';

export default {
  name: 'ModelVersionArtifacts',
  components: {
    PackageFiles: () =>
      import('~/packages_and_registries/package_registry/components/details/package_files.vue'),
    ImportArtifactZone,
    GlButton,
  },
  inject: ['projectPath', 'canWriteModelRegistry', 'importPath'],
  props: {
    modelVersion: {
      type: Object,
      required: true,
    },
    allowArtifactImport: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  computed: {
    packageType() {
      return 'ml_model';
    },
    packageId() {
      return this.modelVersion.packageId;
    },
    showImportArtifactZone() {
      return this.canWriteModelRegistry && this.importPath && this.allowArtifactImport;
    },
  },
  methods: {
    triggerUpload() {
      if (this.$refs.artifactZone) {
        this.$refs.artifactZone.uploadArtifact(this.importPath);
      }
    },
    clearUploads() {
      if (this.$refs.artifactZone) {
        this.$refs.artifactZone.reset();
      }
    },
  },
  i18n: {
    uploadButton: __('Upload'),
    cancelButton: __('Cancel'),
    uploadArtifacts: s__('MlModelRegistry|Upload artifacts'),
  },
};
</script>

<template>
  <div>
    <template v-if="modelVersion.packageId">
      <package-files
        :package-id="packageId"
        :can-delete="canWriteModelRegistry"
        :delete-all-files="true"
        :project-path="projectPath"
        :package-type="packageType"
      >
        <template v-if="showImportArtifactZone" #upload="{ refetch }">
          <h3 data-testid="uploadHeader" class="gl-text-lg">
            {{ $options.i18n.uploadArtifacts }}
          </h3>
          <div class="gl-mb-5">
            <import-artifact-zone
              ref="artifactZone"
              :path="importPath"
              :submit-on-select="false"
              @change="refetch"
            />

            <div class="gl-display-flex gl-justify-content-end gl-mt-3 gl-gap-3">
              <gl-button
                data-testid="upload-button"
                variant="confirm"
                category="primary"
                @click="triggerUpload"
              >
                {{ $options.i18n.uploadButton }}
              </gl-button>
              <gl-button data-testid="clear-button" category="secondary" @click="clearUploads">
                {{ $options.i18n.cancelButton }}
              </gl-button>
            </div>
          </div>
        </template>
      </package-files>
    </template>
  </div>
</template>
