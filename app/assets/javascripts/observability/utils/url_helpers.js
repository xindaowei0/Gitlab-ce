export const buildIframeUrl = (path, baseUrl) => {
  try {
    const urlWithPath = new URL(path, baseUrl);
    return urlWithPath.toString();
  } catch (error) {
    return baseUrl;
  }
};

export const extractTargetPath = (path, baseUrl) => {
  try {
    const url = new URL(path, baseUrl);
    return url.pathname;
  } catch (error) {
    return path;
  }
};
