<script>
import { Head, Link } from '@inertiajs/vue2';

export default {
  components: {
    Head,
    Link,
  },
  props: {},
};
</script>

<template>
  <div>
    <Head title="Groups" />
    <h1>{{ __('Groups') }}</h1>
    <Link href="/inertia">Go to inertia intro page</Link>
  </div>
</template>
