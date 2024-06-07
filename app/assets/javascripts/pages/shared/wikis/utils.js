export function isTemplate() {
  return window.location.href.includes('/wikis/templates/');
}

export function sidebarEntriesToTree(entries) {
  const rootPath = entries[0].path.replace(entries[0].slug, '');
  const entriesMap = entries.reduce((acc, entry) => {
    acc[entry.slug] = entry;
    return acc;
  }, {});

  return entries.reduce((acc, entry) => {
    const parts = entry.slug.split('/');
    let parent = acc;

    for (let i = 0; i < parts.length; i += 1) {
      const part = parts[i];
      const existing = parent.find((child) => child.slug === part);

      if (existing) {
        parent = existing.children;
      } else {
        const subSlug = parts.slice(0, i + 1).join('/');
        const subEntry = entriesMap[subSlug];
        const node = {
          slug: subSlug,
          path: subEntry?.path || `${rootPath}${subSlug}`,
          title: subEntry?.title,
          children: [],
        };

        parent.push(node);
        parent = node.children;
      }
    }

    return acc;
  }, []);
}
