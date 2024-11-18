import UserAvatarImage from './user_avatar_image.vue';

export default {
  component: UserAvatarImage,
  title: 'vue_shared/components/user_avatar/user_avatar_image',
};

const Template = (args, { argTypes }) => ({
  components: { UserAvatarImage },

  props: Object.keys(argTypes),
  template: '<UserAvatarImage v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  lazy: false,
  imgSrc:
    'https://www.gravatar.com/avatar/7a587c72484174192edf9851024cc4f9c3e966ff0ce6e01b96a26e0791a68452?s=80&d=identicon',
  cssClasses: '!gl-mr-0',
  imgAlt: 'Administrator',
  size: 24,
  tooltipText: '',
  tooltipPlacement: 'bottom',
  pseudo: false,
};
