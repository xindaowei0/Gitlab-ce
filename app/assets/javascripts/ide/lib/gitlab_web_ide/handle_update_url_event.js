import { webIDEUrl } from '~/lib/utils/url_utility';

export function handleUpdateUrl({ projectPath, branchName }) {
  const pathnameSegments = ['project', projectPath, 'edit', branchName, '-'];
  const newUrl = webIDEUrl(`/${pathnameSegments.join('/')}/`);

  window.history.replaceState(null, '', newUrl);
}
