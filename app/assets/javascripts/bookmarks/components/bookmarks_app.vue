<script>
export default {
  data() {
    return {
      bookmarks: {},
    };
  },
  mounted() {
    this.bookmarks = JSON.parse(localStorage.getItem('my-bookmarks')) || {};
  },
};
</script>

<template>
  <div>
    <ul>
      <li v-for="(bookmark, href, index) in bookmarks" :key="index">
        <a :href="href">{{ bookmark.title }}</a>
      </li>
    </ul>
  </div>
</template>
