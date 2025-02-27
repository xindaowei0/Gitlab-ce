<script>
import { __ } from '~/locale';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import PipelineInputsTable from './pipeline_inputs_table.vue';

export default {
  name: 'PipelineInputsForm',
  components: {
    CrudComponent,
    PipelineInputsTable,
  },
  props: {},
  data() {
    return {
      inputs: [
        {
          name: 'username',
          description: __('This is a username.'),
          type: 'string',
          value: 'testuser',
        },
        {
          name: 'thisOrThat',
          description: __('testing a boolean'),
          type: 'boolean',
          value: 'true',
        },
        {
          name: 'lalala',
          description: __('This is something else.'),
          type: 'number',
          value: '001',
        },
        {
          name: 'userID',
          description: __('This is an ID.'),
          type: 'array',
          value: '1',
          options: ['1', '2', '3'],
        },
      ],
    };
  },
  methods: {
    updateInput(updatedInput) {
      const index = this.inputs.findIndex((input) => input.name === updatedInput.name);
      if (index !== -1) {
        const updatedInputs = [...this.inputs];
        updatedInputs[index] = { ...updatedInput };
        this.inputs = updatedInputs;
      }
      // TODO: emit the full array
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
    <pipeline-inputs-table :inputs="inputs" @update:input="updateInput" />
  </crud-component>
</template>
