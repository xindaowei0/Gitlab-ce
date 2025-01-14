import { GlBadge, GlIcon } from '@gitlab/ui';
import MultipleChoice from './multiple_choice.vue';
import MultipleChoiceItem from './multiple_choice_item.vue';

export default {
  component: MultipleChoice,
  title: 'vue_shared/form/multiple_choice',
};

const data = () => ({
  selected: ['option', 'option-two'],
});

const Template = () => ({
  components: { MultipleChoice, MultipleChoiceItem, GlBadge, GlIcon },
  data,
  template: `<multiple-choice :selected="selected">
    <multiple-choice-item value="option" title="Option name" description="This is a description for this option. Descriptions are optional." :disabled="false"></multiple-choice-item>
    <multiple-choice-item value="option-two" title="Option name" description="This is a description for this option. Descriptions are optional." :disabled="false"></multiple-choice-item>
    <multiple-choice-item value="option-3" description="This is a description for this option. Descriptions are optional." :disabled="false">
      Option name
      <gl-badge variant="muted">Beta</gl-badge>
      <div class="gl-flex gl-gap-2">
        <gl-icon name="tanuki" />
        <gl-icon name="github" />
        <gl-icon name="bitbucket" />
        <gl-icon name="gitea" />
      </div>
    </multiple-choice-item>
    <multiple-choice-item value="option-4" title="Option name" description="This is a description for this option. Descriptions are optional." :disabled="true" disabledMessage="This option is available only in other cases"></multiple-choice-item>
  </multiple-choice>`,
});

export const Default = Template.bind({});
