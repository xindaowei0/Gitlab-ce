export function sortFindingsByFile(newErrors = []) {
  const files = {};
  newErrors.forEach(({ line, description, severity, filePath, webUrl, engineName }) => {
    const normalizedPath = filePath.startsWith('./') ? filePath.slice(2) : filePath;

    if (!files[normalizedPath]) {
      files[normalizedPath] = [];
    }
    files[normalizedPath].push({
      line,
      description,
      severity: severity.toLowerCase(),
      filePath: normalizedPath,
      webUrl,
      engineName,
    });
  });

  const sortedFiles = Object.keys(files)
    .sort()
    .reduce((acc, key) => {
      acc[key] = files[key];
      return acc;
    }, {});
  return { files: sortedFiles };
}
