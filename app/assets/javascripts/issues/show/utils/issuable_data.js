export const issuableInitialDataById = (id) => {
  try {
    const el = document.getElementById(id);
    if (!el?.dataset?.initial) return null;

    return JSON.parse(el.dataset.initial);
  } catch (e) {
    return null;
  }
};

const isIssuableIncident = (data) => {
  return data?.issueType === 'incident';
};

const isIssuableServiceDeskIssue = (data) => {
  return data?.issueType === 'issue' && data?.authorUsername === 'support-bot';
};

export const isLegacyIssueType = (issuableData) => {
  return isIssuableIncident(issuableData) || isIssuableServiceDeskIssue(issuableData);
};
