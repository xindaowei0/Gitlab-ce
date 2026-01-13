---
stage: none
group: unassigned
info: Any user with at least the Maintainer role can merge updates to this content. For details, see https://docs.gitlab.com/development/development_processes/#development-guidelines-review.
title: Custom Elements Configuration
---

## Overview

Custom elements are HTML elements not recognized as Vue components. GitLab uses several custom elements like `gl-emoji`, `fe-island-duo-next`, and `fe-island-visual-ci-editor`.

## Vue 2 vs Vue 3

**Vue 2** used `Vue.config.ignoredElements` to register custom elements:

```javascript
Vue.config.ignoredElements = ['gl-emoji', 'fe-island-duo-next'];
```

**Vue 3** uses `compilerOptions.isCustomElement` instead.

## Fixing Custom Element Resolution Errors

If you see: `Failed to resolve component: new-component-name`, configure your build system:

### Vite

Update `vite.config.js`:

```javascript
export default {
  vue: {
    template: {
      compilerOptions: {
        isCustomElement: (tag) => ['gl-emoji', 'fe-island-duo-next', 'fe-island-visual-ci-editor', 'new-component-name'].includes(tag)
      }
    }
  }
}
```

### Webpack

Update webpack Vue loader options:

```javascript
{
  test: /\.vue$/,
  loader: 'vue-loader',
  options: {
    compilerOptions: {
      isCustomElement: (tag) => ['gl-emoji', 'fe-island-duo-next', 'fe-island-visual-ci-editor'].includes(tag)
    }
  }
}
```

## Common GitLab Custom Elements

- `gl-emoji` - Emoji rendering
- `fe-island-duo-next` - Duo Next feature
- `fe-island-visual-ci-editor` - Visual CI editor
