# Automated migration from Vuex to Pinia

You can find [ast-grep](https://ast-grep.github.io/) codemods in this folder that will ease your migration from Vuex to Pinia.

[Install ast-grep](https://ast-grep.github.io/guide/quick-start.html#installation) on your system before proceeding.

You'll find these `ast-grep` rule sets in the folder:

`body.yml` – transforms references to `state`, `getters`, `rootGetters`, `rootState`, `dispatch` and `commit` to Pinia API

The `body.yml` rule set **should be run multiple times** on **every** file until you get no prompt.
This is because an expression might reference two Vuex APIs at the same time, for example: `commit(types.FOO, getters.bar)`.
Since `ast-grep` is single pass it will only complete one of the transformations.

Rules for each of the store files:

* `actions.yml`
* `getters.yml`
* `mutations.yml`

When you're prompted to interactively apply transformations you can hit `A` on your keyboard to apply all of them at once.

After you've applied all the transformations always check the target file manually to see if the resulting code is right.

## Migrations

Below you'll find commands that you should run to migrate your Vuex store to Pinia.

Important: the mods don't cover spec files, you'll have to manually migrate them.

Vuex module calls are replaced using Pinia conventions:

1. `dispatch('anotherModule/action', ...args, { root: true })` → `useAnotherModule().action(...args)`
1. `dispatch('action', ...args, { root: true })` → `useRootStore().action(...args)`
1. `rootGetters['anotherModule/getter']` → `useAnotherModule().getter`
1. `rootGetters.getter` → `useRootStore().getter`
1. `rootState.anotherModule.state` → `useAnotherModule().state`

If you have not yet migrated a dependent module (`useAnotherModule` and `useRootStore` in the examples above) you can create a temporary dummy store.


### Actions

Run these commands on an `actions.js` file in your store:

1. `sg scan --rule tooling/codemods/vuex-to-pinia/body.rule.yml app/assets/javascripts/path-to-your-store/actions.js -i`
    
    Don't forget to run this multiple times.
1. `sg scan --rule tooling/codemods/vuex-to-pinia/actions.rule.yml app/assets/javascripts/path-to-your-store/actions.js -i`

### Mutations

Run these commands on a `mutations.js` file in your store:

1. `sg scan --rule tooling/codemods/vuex-to-pinia/body.rule.yml app/assets/javascripts/path-to-your-store/mutations.js -i`

   Don't forget to run this multiple times.
1. `sg scan --rule tooling/codemods/vuex-to-pinia/mutations.rule.yml app/assets/javascripts/path-to-your-store/mutations.js -i`

### Getters

Run these commands on a `getters.js` file in your store:

1. `sg scan --rule tooling/codemods/vuex-to-pinia/body.rule.yml app/assets/javascripts/path-to-your-store/getters.js -i`

   Don't forget to run this multiple times.
1. `sg scan --rule tooling/codemods/vuex-to-pinia/getters.rule.yml app/assets/javascripts/path-to-your-store/getters.js -i`
