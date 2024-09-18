import { mount } from '@vue/test-utils';
import Vue from 'vue';
import locale from '~/locale';
import Translate from '~/vue_shared/translate';
import Component from './translate_spec.vue';

Vue.use(Translate);

describe('Vue translate filter', () => {
  const createTranslationMock = (key, ...translations) => {
    locale.textdomain('app');

    locale.options.locale_data = {
      app: {
        '': {
          domain: 'app',
          lang: 'vo',
          plural_forms: 'nplurals=2; plural=(n != 1);',
        },
        [key]: translations,
      },
    };
  };

  it('translate singular text (`__`)', () => {
    const key = 'singular';
    const translation = 'singular_translated';
    createTranslationMock(key, translation);

    const wrapper = mount(Component);

    expect(wrapper.find('#singular').text()).toBe(translation);
  });

  it('translate plural text (`n__`) without any substituting text', () => {
    const key = 'plural';
    const translationPlural = 'plural_multiple translation';
    createTranslationMock(key, 'plural_singular translation', translationPlural);

    const wrapper = mount(Component);

    expect(wrapper.find('#plural').text()).toBe(translationPlural);
  });

  describe('translate plural text (`n__`) with substituting %d', () => {
    const key = '%d day';

    beforeEach(() => {
      createTranslationMock(key, '%d singular translated', '%d plural translated');
    });

    it('and n === 1', () => {
      const wrapper = mount(Component);

      expect(wrapper.find('#plural-sub-01').text()).toBe('1 singular translated');
    });

    it('and n > 1', () => {
      const wrapper = mount(Component);
      expect(wrapper.find('#plural-sub-02').text()).toBe('2 plural translated');
    });
  });

  describe('translates text with context `s__`', () => {
    const key = 'Context|Foobar';
    const translation = 'Context|Foobar translated';
    const expectation = 'Foobar translated';

    beforeEach(() => {
      createTranslationMock(key, translation);
    });

    it('and using two parameters', () => {
      const wrapper = mount(Component);

      expect(wrapper.find('#context-two').text()).toBe(expectation);
    });

    it('and using the pipe syntax', () => {
      const wrapper = mount(Component);

      expect(wrapper.find('#context-pipe').text()).toBe(expectation);
    });
  });

  it('translate multi line text', () => {
    const translation = 'multiline string translated';
    createTranslationMock('multiline string', translation);

    const wrapper = mount(Component);

    expect(wrapper.find('#multiline-singular').text()).toBe(translation);
  });

  it('translate pluralized multi line text', () => {
    const translation = 'multiline string plural';

    createTranslationMock('multiline string', 'multiline string singular', translation);

    const wrapper = mount(Component);

    expect(wrapper.find('#multiline-plural').text()).toBe(translation);
  });

  it('translate pluralized multi line text with context', () => {
    const translation = 'multiline string with context';

    createTranslationMock('Context| multiline string', translation);

    const wrapper = mount(Component);

    expect(wrapper.find('#multiline-context').text()).toBe(translation);
  });
});
