<script>
import { convertCandidateFromGraphql } from '~/ml/model_registry/utils';
import * as i18n from '../translations';
import CandidateDetail from './candidate_detail.vue';
import ImportArtifactZone from './import_artifact_zone.vue';

export default {
  name: 'ModelVersionDetail',
  components: {
    PackageFiles: () =>
      import('~/packages_and_registries/package_registry/components/details/package_files.vue'),
    CandidateDetail,
    ImportArtifactZone,
  },
  inject: ['projectPath', 'importPath', 'canWriteModelRegistry'],
  props: {
    modelVersion: {
      type: Object,
      required: true,
    },
  },
  computed: {
    packageType() {
      return 'ml_model';
    },
    candidate() {
      return convertCandidateFromGraphql(this.modelVersion.candidate);
    },
    packageId() {
      return this.modelVersion.packageId;
    },
    showImportArtifactZone() {
      return this.canWriteModelRegistry && this.importPath;
    },
  },
  methods: {
    refresh() {
      this.$refs.packageFilesId.refreshPackageFiles();
    },
  },
  i18n,
};
</script>

<template>
  <div>
    <h3 class="gl-font-lg gl-mt-5">{{ $options.i18n.DESCRIPTION_LABEL }}</h3>

    <div v-if="modelVersion.description">
      {{ modelVersion.description }}
    </div>
    <div v-else class="gl-text-secondary">
      {{ $options.i18n.NO_DESCRIPTION_PROVIDED_LABEL }}
    </div>

    <template v-if="modelVersion.packageId">
      <package-files
        ref="packageFilesId"
        :package-id="packageId"
        :project-path="projectPath"
        :package-type="packageType"
      />
      <import-artifact-zone v-if="showImportArtifactZone" :path="importPath" @change="refresh" />
    </template>

    <div class="gl-mt-5">
      <span class="gl-font-weight-bold">{{ $options.i18n.MLFLOW_ID_LABEL }}:</span>
      {{ candidate.info.eid }}
    </div>

    <candidate-detail :candidate="candidate" :show-info-section="false" />
  </div>
</template>
