<script>
import { GlModal, GlForm, GlFormFields, GlFormDate, GlAlert } from '@gitlab/ui';
import { formValidators } from '@gitlab/ui/dist/utils';
import { s__ } from '~/locale';
import { isInPast, fallsBefore } from '~/lib/utils/datetime_utility';
import { reportToSentry } from '~/ci/utils';
import { snoozeTodo } from '../utils';

const FORM_ID = 'custom-snooze-form';

export default {
  components: {
    GlModal,
    GlForm,
    GlFormFields,
    GlFormDate,
    GlAlert,
  },
  props: {
    todo: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      fields: {
        time: {
          label: this.$options.i18n.snoozeUntil,
          groupAttrs: { 'data-testid': 'time-input' },
          inputAttrs: { type: 'time' },
          validators: [formValidators.required(s__('Todos|The time is required.'))],
        },
        date: {
          label: this.$options.i18n.on,
          groupAttrs: { 'data-testid': 'date-input' },
          validators: [
            formValidators.required(s__('Todos|The date is required.')),
            formValidators.factory(s__("Todos|Snooze date can't be in the past."), (val) => {
              const [year, month, day] = val.split('-').map(Number);

              const date = new Date();
              date.setDate(day);
              date.setMonth(month - 1);
              date.setFullYear(year);

              return !isInPast(date);
            }),
          ],
        },
      },
      formValues: {},
      isLoading: false,
      hasError: false,
    };
  },
  computed: {
    actionPrimary() {
      return {
        text: s__('Todos|Snooze'),
        attributes: {
          type: 'submit',
          variant: 'confirm',
          form: FORM_ID,
          loading: this.isLoading,
        },
      };
    },
    datetime() {
      if (!this.formValues?.time || !this.formValues?.date) {
        return null;
      }
      return new Date(`${this.formValues.date}T${this.formValues.time}`);
    },
    datetimeIsInPast() {
      if (this.datetime === null) {
        return false;
      }
      return fallsBefore(this.datetime, new Date());
    },
  },
  methods: {
    show() {
      this.$refs.modal.$refs.modal.show();
    },
    async handleSubmit() {
      this.hasError = false;
      if (this.datetimeIsInPast) {
        return;
      }
      this.$emit('submit');

      this.isLoading = true;
      try {
        const { data } = await snoozeTodo(this.$apollo, this.todo, this.datetime);

        if (data.errors?.length) {
          throw new Error(data.errors.join(', '));
        } else {
          this.$emit('snoozed');
        }
      } catch (error) {
        reportToSentry(this.$options.name, error);
        this.hasError = true;
      } finally {
        this.isLoading = false;
      }
    },
  },
  FORM_ID,
  i18n: {
    snooze: s__('Todos|Snooze'),
    snoozeUntil: s__('Todos|Snooze until:'),
    on: s__('Todos|On:'),
    datetimeInPastError: s__('Todos|The selected date and time cannot be in the past.'),
    snoozeError: s__('Todos|Failed to snooze todo. Try again later.'),
  },
};
</script>

<template>
  <gl-modal
    ref="modal"
    modal-id="custom-snooze-todo-modal"
    :title="$options.i18n.snooze"
    :action-primary="actionPrimary"
    @primary.prevent="$emit('primary')"
  >
    <gl-alert v-if="hasError" data-testid="snooze-error" variant="danger" :dismissible="false">{{
      $options.i18n.snoozeError
    }}</gl-alert>
    <gl-form :id="$options.FORM_ID" @submit.prevent>
      <gl-form-fields
        v-model="formValues"
        :fields="fields"
        :form-id="$options.FORM_ID"
        @submit="handleSubmit"
      >
        <template #input(date)="{ input, blur: validate }">
          <gl-form-date
            @change="
              ($event) => {
                input($event);
                validate();
              }
            "
            @blur="validate"
          />
        </template>
      </gl-form-fields>
    </gl-form>
    <div v-if="datetimeIsInPast" class="gl-text-danger" data-testid="datetime-in-past-error">
      {{ $options.i18n.datetimeInPastError }}
    </div>
  </gl-modal>
</template>
