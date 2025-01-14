import { GlBadge, GlIcon } from '@gitlab/ui';
import SingleChoice from './single_choice.vue';
import SingleChoiceItem from './single_choice_item.vue';

export default {
  component: SingleChoice,
  title: 'vue_shared/form/single_choice',
};

const data = () => ({
  checked: 'option',
});

const Template = () => ({
  components: { SingleChoice, SingleChoiceItem, GlBadge, GlIcon },
  data,
  template: `<single-choice :checked="checked">
    <single-choice-item value="option" title="Option name" description="This is a description for this option. Descriptions are optional." :disabled="false"></single-choice-item>
    <single-choice-item value="option-two" title="Option name" description="This is a description for this option. Descriptions are optional." :disabled="false"></single-choice-item>
    <single-choice-item value="option-3" description="This is a description for this option. Descriptions are optional." :disabled="false">
      Option name
      <gl-badge variant="muted">Beta</gl-badge>
      <div class="gl-flex gl-gap-2">
        <gl-icon name="tanuki" />
        <gl-icon name="github" />
        <gl-icon name="bitbucket" />
        <gl-icon name="gitea" />
      </div>
    </single-choice-item>
    <single-choice-item value="option-4" title="Option name" description="This is a description for this option. Descriptions are optional." :disabled="true" disabledMessage="This option is available only in other cases"></single-choice-item>
  </single-choice>`,
});

export const Default = Template.bind({});
