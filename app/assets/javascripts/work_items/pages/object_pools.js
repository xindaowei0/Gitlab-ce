const getAssignees = (widgets) => {
  const found = widgets.find((widget) => widget.assignees !== undefined);
  if (found?.assignees) {
    return found.assignees?.nodes;
  }
  return [];
};

const getLabels = (widgets) => {
  const found = widgets.find((widget) => widget.labels !== undefined);
  if (found?.labels) {
    return found.labels?.nodes;
  }
  return [];
};

const getMilestone = (widgets) => {
  const found = widgets.find((widget) => widget.milestone !== undefined);
  if (found?.milestone) {
    return found.milestone;
  }
  return undefined;
};

const getIteration = (widgets) => {
  const found = widgets.find((widget) => widget.iteration !== undefined);
  if (found?.iteration) {
    return found.iteration;
  }
  return undefined;
};

const getHealthStatus = (widgets) => {
  const found = widgets.find((widget) => widget.healthStatus !== undefined);
  if (found?.healthStatus) {
    return found.healthStatus;
  }
  return undefined;
};

const getReactions = (widgets) => {
  const found = widgets.find((widget) => widget.awardEmoji !== undefined);
  if (found?.awardEmoji) {
    return found.awardEmoji.nodes;
  }
  return [];
};

const getWeight = (widgets) => {
  const found = widgets.find((widget) => widget.weight !== undefined);
  if (found?.weight) {
    return { value: found.weight };
  }
  return undefined;
};

const transformItem = (input) => {
  return {
    id: input.id,
    title: input.title,
    state: input.state,
    type: input.workItemType,
    reference: input.reference,
    author: input.author,
    assignees: getAssignees(input.widgets),
    labels: getLabels(input.widgets),
    milestone: getMilestone(input.widgets),
    iteration: getIteration(input.widgets),
    healthStatus: getHealthStatus(input.widgets),
    webUrl: input.webUrl,
    confidential: input.confidential,
    reactions: getReactions(input.widgets),
    weight: getWeight(input.widgets),
  };
};

export const buildPools = (rawList) => {
  const pools = {
    workItems: new Map(),
    labels: new Map(),
    users: new Map(),
    milestones: new Map(),
    healthStatus: new Map(),
    iterations: new Map(),
    weights: new Map(),
  };
  for (const raw of rawList) {
    const i = transformItem(raw);

    const { labels, assignees, author, milestone, healthStatus, iteration, weight } = i;
    const workItemId = i.id;

    // populate work item pool
    if (!pools.workItems.has(workItemId)) {
      pools.workItems.set(workItemId, {
        id: workItemId,
        labels: labels.map((l) => l.id),
        author: author.id,
        assignees: assignees?.map((a) => a.id) || [],
        ...i,
      });
    }

    // populate labels pool
    for (const label of labels) {
      const labelEntry = pools.labels.get(label.id) || { id: label.id, workItems: [], ...label };
      labelEntry.workItems.push(workItemId);
      pools.labels.set(label.id, labelEntry);
    }

    // populate users pool with authors
    const authorEntry = pools.users.get(author.id) || {
      id: author.id,
      authored: [],
      assigned: [],
      ...author,
    };
    authorEntry.authored.push(workItemId);
    pools.users.set(author.id, authorEntry);

    // add assignees to users pool
    if (assignees) {
      for (const assignee of assignees) {
        const assigneeEntry = pools.users.get(assignee.id) || {
          id: assignee.id,
          authored: [],
          assigned: [],
          ...assignee,
        };
        assigneeEntry.assigned.push(workItemId);
        pools.users.set(assignee.id, assigneeEntry);
      }
    }

    // populate milestones pool
    if (milestone) {
      const milestoneEntry = pools.milestones.get(milestone.id) || {
        id: milestone.id,
        workItems: [],
        ...milestone,
      };
      milestoneEntry.workItems.push(workItemId);
      pools.milestones.set(milestone.id, milestoneEntry);
    }

    // populate health status pool
    if (healthStatus) {
      const healthStatusEntry = pools.healthStatus.get(healthStatus) || {
        id: healthStatus,
        title: healthStatus,
        workItems: [],
      };
      healthStatusEntry.workItems.push(workItemId);
      pools.healthStatus.set(healthStatus, healthStatusEntry);
    }

    // populate iteration pool
    if (iteration) {
      const cadence = iteration.iterationCadence;
      const iterationEntry = pools.iterations.get(cadence.id) || {
        id: cadence.id,
        title: cadence.title,
        workItems: [],
        ...cadence,
      };
      iterationEntry.workItems.push(workItemId);
      pools.iterations.set(cadence.id, iterationEntry);
    }

    // populate weight pool
    if (weight) {
      const weightStr = weight.value.toString();
      const weightEntry = pools.weights.get(weightStr) || {
        id: weightStr,
        title: weightStr,
        workItems: [],
      };
      weightEntry.workItems.push(workItemId);
      pools.weights.set(weightStr, weightEntry);
    }
  }

  return {
    workItems: Object.fromEntries(pools.workItems),
    labels: Object.fromEntries(pools.labels),
    users: Object.fromEntries(pools.users),
    milestones: Object.fromEntries(pools.milestones),
    healthStatus: Object.fromEntries(pools.healthStatus),
    iterations: Object.fromEntries(pools.iterations),
    weights: Object.fromEntries(pools.weights),
  };
};
