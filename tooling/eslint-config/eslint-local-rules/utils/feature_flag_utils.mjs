import { readdirSync, existsSync } from 'node:fs';
import path from 'node:path';

const FEATURE_FLAG_PATHS = [
  'config/feature_flags',
  'ee/config/feature_flags',
  'jh/config/feature_flags',
];

function snakeToCamel(str) {
  return str.replace(/_([a-z])/g, (_, letter) => letter.toUpperCase());
}

export function getAllFeatureFlags() {
  const flags = new Set();

  FEATURE_FLAG_PATHS.forEach((basePath) => {
    if (!existsSync(basePath)) {
      return;
    }

    const scanDirectory = (dir) => {
      try {
        const entries = readdirSync(dir, { withFileTypes: true });

        entries.forEach((entry) => {
          const fullPath = path.join(dir, entry.name);

          try {
            if (entry.isDirectory()) {
              scanDirectory(fullPath);
            } else if (entry.isFile() && entry.name.endsWith('.yml')) {
              const flagName = path.basename(entry.name, '.yml');
              flags.add(flagName);
            }
          } catch (entryError) {
            // Skip individual files/directories that can't be accessed
            // This prevents a single permission issue from breaking the entire scan
            console.warn(`Warning: Could not process ${fullPath}: ${entryError.message}`);
          }
        });
      } catch (dirError) {
        // Skip directories that can't be read
        // This allows linting to continue even if some feature flag directories are inaccessible
        console.warn(`Warning: Could not read directory ${dir}: ${dirError.message}`);
      }
    };

    try {
      scanDirectory(basePath);
    } catch (baseError) {
      // Skip base paths that can't be accessed
      console.warn(`Warning: Could not scan feature flags in ${basePath}: ${baseError.message}`);
    }
  });

  return flags;
}

export function convertFeatureFlagToCamelCase(snakeCaseFlag) {
  return snakeToCamel(snakeCaseFlag);
}

export function isFeatureFlagDefined(flagName) {
  const allFlags = getAllFeatureFlags();
  return allFlags.has(flagName);
}
