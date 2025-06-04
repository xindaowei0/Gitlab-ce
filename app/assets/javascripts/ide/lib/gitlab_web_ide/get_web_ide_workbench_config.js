import * as packageJSON from '@gitlab/web-ide/package.json';
import { pingWebIDEWorkbench } from '@gitlab/web-ide';
import { sha256 } from '~/lib/utils/text_utility';
import { getGitLabUrl } from './get_gitlab_url';

/**
 * Generates a base64 string based on the GitLab instance origin and the current username.
 * @returns {string}
 */
export const generateDedicatedWorkbenchOriginUrl = async () => {
  const digest = await sha256(`${window.location.origin}-${window.gon.current_username}`);
  const digestShort = digest.slice(0, 30);
  const workbenchVersion = packageJSON.version;

  return `https://workbench-${digestShort}.staging.cdn.web-ide.gitlab-static.net/gitlab-web-ide-vscode-workbench-${workbenchVersion}`;
};

export const generateDedicatedExtensionsHostOriginUrl = () => {
  const workbenchVersion = packageJSON.version;

  return `https://{{uuid}}.staging.cdn.web-ide.gitlab-static.net/gitlab-web-ide-vscode-workbench-${workbenchVersion}/vscode`;
};

export const getWebIDEWorkbenchConfig = async () => {
  try {
    const workbenchBaseUrl = await generateDedicatedWorkbenchOriginUrl();
    const extensionsHostBaseUrl = generateDedicatedExtensionsHostOriginUrl();

    await pingWebIDEWorkbench(document.body, { workbenchBaseUrl });

    return {
      workbenchBaseUrl,
      extensionsHostBaseUrl,
      crossOriginExtensionHost: true,
    };
  } catch (e) {
    return {
      workbenchBaseUrl: getGitLabUrl(process.env.GITLAB_WEB_IDE_PUBLIC_PATH),
      crossOriginExtensionHost: false,
    };
  }
};
