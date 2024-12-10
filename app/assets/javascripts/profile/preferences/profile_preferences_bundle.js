import Vue from 'vue';
import { GlToast } from '@gitlab/ui';
import { initListboxInputs } from '~/vue_shared/components/listbox_input/init_listbox_inputs';
import ProfilePreferences from './components/profile_preferences.vue';

function initTextEditorPreference() {
  const checkboxSelector = 'input[type="checkbox"][name="user[default_text_editor_enabled]"]';
  const radioSelector = 'input[type="radio"][name="user[text_editor]"]';
  const hiddenFieldSelector = 'input[type="hidden"][name="user[text_editor]"]';

  const checkbox = document.querySelector(checkboxSelector);
  const radioButtons = [...document.querySelectorAll(radioSelector)];
  const hiddenField = document.querySelector(hiddenFieldSelector);

  const onChange = () => {
    if (checkbox.checked) {
      radioButtons.forEach((radio) => radio.removeAttribute('disabled'));
      hiddenField.setAttribute('disabled', 'disabled');
    } else {
      radioButtons.forEach((radio) => radio.setAttribute('disabled', 'disabled'));
      hiddenField.removeAttribute('disabled');
    }

    // if none of the radio buttons are checked, check the first one
    if (!radioButtons.some((radio) => radio.checked)) {
      radioButtons[0].checked = true;
    }
  };

  checkbox.addEventListener('change', onChange);
  onChange();
}

export default () => {
  initListboxInputs();
  initTextEditorPreference();

  const el = document.querySelector('#js-profile-preferences-app');
  const formEl = document.querySelector('#profile-preferences-form');
  const shouldParse = ['integrationViews', 'colorModes', 'themes', 'userFields'];

  const provide = Object.keys(el.dataset).reduce(
    (memo, key) => {
      let value = el.dataset[key];
      if (shouldParse.includes(key)) {
        value = JSON.parse(value);
      }

      return { ...memo, [key]: value };
    },
    { formEl },
  );

  Vue.use(GlToast);

  return new Vue({
    el,
    name: 'ProfilePreferencesApp',
    provide,
    render: (createElement) => createElement(ProfilePreferences),
  });
};
