<script>
import recordMockProps from '../../../record_mock_props';

export default {
  name: 'IssuableDiscussion',
  mounted() {
    recordMockProps(this);
  },
};
</script>

<template>
  <section class="issuable-discussion">
    <div>
      <ul class="notes main-notes-list timeline">
        <slot name="discussion"></slot>
      </ul>
    </div>
  </section>
</template>
