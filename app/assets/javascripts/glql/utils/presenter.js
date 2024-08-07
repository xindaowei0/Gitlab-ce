import Vue from 'vue';
import LinkPresenter from '../components/presenters/link.vue';
import TextPresenter from '../components/presenters/text.vue';
import TablePresenter from '../components/presenters/table.vue';
import ListPresenter from '../components/presenters/list.vue';

const presentersByDisplayType = {
  table: TablePresenter,

  list: ListPresenter,
  unorderedList: ListPresenter,
  bulletList: ListPresenter,
  orderedList: ListPresenter,
  numericList: ListPresenter,
};

const olProps = { listType: 'ol' };
const ulProps = { listType: 'ul' };

const additionalPropsByDisplayType = {
  list: ulProps,
  unorderedList: ulProps,
  bulletList: ulProps,
  orderedList: olProps,
  numericList: olProps,
};

export function presenterFor(field) {
  if (typeof field === 'object') return LinkPresenter;

  return TextPresenter;
}

export const mountPresenter = async (element, { data, config = {}, ...props }) => {
  if (!element.parentNode) return undefined;

  const container = document.createElement('div');
  element.parentNode.replaceChild(container, element);

  const { display } = config;
  const Presenter = presentersByDisplayType[display] || TablePresenter;
  const additionalProps = additionalPropsByDisplayType[display] || {};

  return new Vue({
    el: container,
    render(h) {
      return h(Presenter, { props: { data, config, ...props, ...additionalProps } });
    },
  });
};
