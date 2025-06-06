import Vue from 'vue';
import VueRouter from 'vue-router';
import AiWorkflowsIndex from '../pages/ai_workflows_index.vue';
import { AI_WORKFLOWS_INDEX } from './constants';

Vue.use(VueRouter);

export const createRouter = (base) => {
  return new VueRouter({
    base,
    mode: 'history',
    routes: [
      { name: AI_WORKFLOWS_INDEX, path: '', component: AiWorkflowsIndex, alias: '/workflow' },
    ],
  });
};
