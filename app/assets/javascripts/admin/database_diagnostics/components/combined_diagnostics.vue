<script>
import CollationChecker from './collation_checker.vue';
import SchemaChecker from './schema_checker.vue';

export default {
  components: {
    CollationChecker,
    SchemaChecker,
  },
  props: {
    runCollationCheckUrl: String,
    collationCheckResultsUrl: String,
    runSchemaCheckUrl: String,
    schemaCheckResultsUrl: String
  }
};
</script>

// combined_diagnostics.vue
<template>
  <div class="diagnostics-container">
    <div class="diagnostics-section">
      <h2>Database Collation Checker</h2>
      <CollationChecker
        :runCollationCheckUrl="runCollationCheckUrl"
        :collationCheckResultsUrl="collationCheckResultsUrl"
      />
    </div>

    <div class="diagnostics-section">
      <h2>Database Schema Checker</h2>
      <SchemaChecker
        :runSchemaCheckUrl="runSchemaCheckUrl"
        :schemaCheckResultsUrl="schemaCheckResultsUrl"
      />
    </div>
  </div>
</template>
