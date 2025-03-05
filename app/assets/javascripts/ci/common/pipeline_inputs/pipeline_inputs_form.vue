<script>
import { s__ } from '~/locale';
import { createAlert } from '~/alert';
import { reportToSentry } from '~/ci/utils';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import PipelineInputsTable from './pipeline_inputs_table.vue';
import getPipelineInputsQuery from './graphql/queries/ci_pipeline_creation_inputs.query.graphql';

export default {
  name: 'PipelineInputsForm',
  components: {
    CrudComponent,
    PipelineInputsTable,
  },
  props: {
    fullPath: {
      type: String,
      required: true,
    },
    queryRef: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      inputs: [],
    };
  },
  apollo: {
    inputs: {
      query: getPipelineInputsQuery,
      variables() {
        return {
          fullPath: this.fullPath,
          ref: this.queryRef,
        };
      },
      update({ project }) {
        return project?.ciPipelineCreationInputs || [];
      },
      error(error) {
        createAlert({
          message: s__('Pipelines|There was a problem fetching the pipeline inputs.'),
        });
        reportToSentry(this.$options.name, error);
      },
    },
  },
  methods: {
    handleInputUpdated(updatedInput) {
      this.inputs = this.inputs.map((input) =>
        input.name === updatedInput.name ? updatedInput : input,
      );
      // TODO: emit this update
    },
  },
};
</script>

<template>
  <crud-component
    :count="inputs.length"
    :description="__('Specify the input values to use in this pipeline.')"
    :title="s__('Pipelines|Inputs')"
    icon="code"
  >
    <pipeline-inputs-table :inputs="inputs" @update="handleInputUpdated" />
  </crud-component>
</template>
