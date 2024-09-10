<script>
import { Head } from '@inertiajs/vue2';

export default {
  components: {
    Head,
  },
  props: {
  },
};
</script>

<template>
  <div>
    <Head title="Welcome" /></Head>
    <h1>{{ __('Welcome!') }}</h1>
    <p>{{ __('Hello, welcome to your first Inertia app.') }}</p>
  </div>
</template>
