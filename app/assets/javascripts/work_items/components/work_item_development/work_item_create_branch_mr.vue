<script>

export default {
  inject: ['canCreatePath'],
};
</script>

<template>
  <div>
    {{ canCreatePath }}
  </div>
</template>
