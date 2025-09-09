import path from 'node:path';
import vue from '@vitejs/plugin-vue';
import { defineConfig } from 'vite';

export default defineConfig({
  plugins: [vue({ customElement: true })],
  define: {
    __VUE_OPTIONS_API__: JSON.stringify(true), // set per your usage
    __VUE_PROD_DEVTOOLS__: JSON.stringify(false),
  },
  build: {
    lib: {
      entry: './src/main.ts',
      formats: ['iife'], // easiest for legacy host
      name: 'DuoNext',
      fileName: () => 'duo_next.js',
    },
    rollupOptions: {
      // bundle everything, including Vue runtime
      external: [],
      output: {
        // CE + IIFE + dynamic imports don't mix; inline them just in case
        inlineDynamicImports: true,
      },
    },
    target: 'es2019',
    // optional but helps ensure prod code paths:
    minify: 'terser',
    terserOptions: {
      compress: {
        global_defs: {
          'process.env.NODE_ENV': 'production',
        },
        passes: 2,
      },
    },
  },
  resolve: {
    alias: {
      '@': path.resolve(__dirname, './src'),
    },
  },
});
