import Vue from 'vue';
import Facade from './components/common/facade.vue';

const renderGlqlNode = async (el) => {
  const container = document.createElement('div');
  el.parentNode.replaceChild(container, el);

  const FacadeInstance = Vue.extend(Facade);
  return new FacadeInstance({ propsData: { query: el.textContent } }).$mount(container);
};

const renderGlqlNodes = (els) => {
  return Promise.all([...els].map(renderGlqlNode));
};

export default renderGlqlNodes;
