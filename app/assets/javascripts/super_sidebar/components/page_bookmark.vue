<script>
import { GlButton } from '@gitlab/ui';

export default {
  components: { GlButton },
  methods: {
    /**
     * Adds a bookmark to localStorage, treating href as unique identifier
     * @param {string} href - URL to bookmark
     * @param {string} title - Display name for the bookmark
     * @returns {boolean} - Success state of operation
     */
    addBookmark() {
      const { href } = window.location;
      const { title } = document;

      // Bail early if we got garbage input
      if (!href || typeof href !== 'string') {
        console.error('Invalid href provided.');
        return false;
      }

      // Get existing bookmarks or create empty object
      const existingBookmarks = JSON.parse(localStorage.getItem('my-bookmarks') || '{}');

      // Add/update bookmark (overwrites if exists - feature not a bug!)
      existingBookmarks[href] = {
        title: title || 'Untitled Bookmark', // Fallback for the "title? what title?" crowd
        dateAdded: new Date().toISOString(),
      };

      // Save back to localStorage
      try {
        localStorage.setItem('my-bookmarks', JSON.stringify(existingBookmarks));
        return true;
      } catch (error) {
        // localStorage can throw if quota exceeded or in private browsing on some browsers
        console.error('Failed to save bookmark! Storage full or unavailable.', error);
        return false;
      }
    },
  },
};
</script>

<template>
  <gl-button icon="bookmark" title="Bookmark this page" @click="addBookmark" />
</template>
