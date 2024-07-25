import { __ } from '~/locale';

export const optionsTree = [
  {
    text: __('Issue updated'),
    value: 'issue_updated',
    children: [
      {
        text: __('Milestone added'),
        value: 'issue_milestone_added',
      },
    ],
  },
  {
    text: __('Related merge request updated'),
    value: 'related_mr_updated',
    children: [
      {
        text: __('Related merge request opened'),
        value: 'related_mr_opened',
      },
      {
        text: __('Related merge request passed to review'),
        value: 'related_mr_reviewing',
      },
      {
        text: __('Related merge request merged'),
        value: 'related_mr_merged',
      },
    ],
  },
];

const onEventContent = `
on_event(
    type="com.gitlab.events.IssueUpdated",
    handler=ensure_correct_issue_labels,
)

on_event(
    type="com.gitlab.events.NewIssue",
    handler=ensure_correct_issue_labels,
)
`;

const defaultContent = `source(
    name="lib",
    project_path="root/flow_library",
)

load("@lib/lib.py", "get_issue", "edit_issue", "get_related_merge_requests")

MILESTONE_BACKLOG_TITLE = "Backlog"

def is_milestone_set(issue):
    milestone = issue.get("milestone")
    return milestone != None and milestone["title"] != MILESTONE_BACKLOG_TITLE


def is_all_mrs_merged(mrs):
    for mr in mrs:
        if mr["state"] == "closed":
            pass  # ignore closed MRs
        elif mr["state"] == "merged":
            pass  # found a merged MR, good!
        else:
            return False  # in review, or something else

    return True


def is_open_mrs_with_reviewer(mrs):
    for mr in mrs:
        if mr["state"] == "opened" and len(mr["reviewers"]) > 0:
            return True

    return False


def is_open_mrs(mrs):
    for mr in mrs:
        if mr["state"] == "opened":
            return True

    return False
`;

const ensureCorrectIssueLabelsContent = (configurations) => `
def ensure_correct_issue_labels(w, ev):
    issue = get_issue(w, ev["proto_data"]["issue"]["id"])
    if issue["state"] == "closed":
        print("Ignoring update to a closed issue")
        return


    labels = set(issue["labels"])  # mutable set. Remove all managed labels.

    label_to_set = None

    mrs = get_related_merge_requests(w, issue["project_id"], issue["iid"])
    ${convertConfigToConditions(configurations)}

    if label_to_set != None:
        labels.add(label_to_set)

    edit_issue(w, issue["project_id"], issue["iid"], labels=labels)
`;

const convertConfigToConditions = (configurations) => {
  const resultingText = configurations.reduce((acc, config) => {
    const { trigger, action } = config;
    return `${acc}
    if ${conditionsMap[trigger.value]}:
        label_to_set = "${action.value[0].title}"`;
  }, '');

  return resultingText;
};

const conditionsMap = {
  issue_milestone_added: `is_milestone_set(issue)`,
  related_mr_opened: `is_open_mrs(mrs)`,
  related_mr_reviewing: `is_open_mrs_with_reviewer(mrs)`,
  related_mr_merged: `len(mrs) > 0 and is_all_mrs_merged(mrs)`,
};

export const convertConfigToCode = (configurations) => `${defaultContent}
${ensureCorrectIssueLabelsContent(configurations)}
${onEventContent}
`;

export const convertCodeToConfig = (code) => {
  const triggersRegex = new RegExp(
    `if (?<condition>.*?):\n        label_to_set = "(?<label>.*?)"`,
    'g',
  );
  let match;
  const result = [];
  while ((match = triggersRegex.exec(code)) !== null) {
    const { condition, label } = match.groups;
    const conditionKey = Object.keys(conditionsMap).find((key) => conditionsMap[key] === condition);
    if (conditionKey) {
      const rootTrigger = optionsTree.find((option) =>
        option.children.some((child) => child.value === conditionKey),
      );
      const trigger = rootTrigger.children.find((child) => child.value === conditionKey);

      result.push({
        rootTrigger,
        trigger,
        action: { attribute: 'labels', value: [{ title: label }] },
      });
    }
  }

  return result;
};
