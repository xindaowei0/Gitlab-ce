import { env } from 'node:process';

export default (router) => (env.VUE_VERSION === '3' ? router.isReady() : router.onReady(() => {}));
