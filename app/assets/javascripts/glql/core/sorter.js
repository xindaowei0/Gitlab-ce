const healthStatuses = {
  onTrack: 1,
  needsAttention: 2,
  atRisk: 3,
};

const states = {
  opened: 1,
  closed: 2,
};

const sortFieldsByType = {
  Issue: 'title',
  Milestone: 'title',
  Label: 'title',
  UserCore: 'username',
};

function valueByType(field, type) {
  return field[sortFieldsByType[type]];
}

function valueByKey(field, key) {
  switch (key) {
    case 'healthStatus':
      return healthStatuses[field];
    case 'state':
      return states[field];
    default:
      return null;
  }
}

function value(field, key = null) {
  if (field === null || typeof field === 'undefined') return null;

  // eslint-disable-next-line no-underscore-dangle
  const val = valueByType(field, field.__typename) || valueByKey(field, key);
  if (val) return val;

  if (typeof field === 'boolean' || typeof field === 'number') return field;
  if (typeof field === 'string' && String(Number(field)) === field) return Number(field);
  if (typeof field === 'object' && Array.isArray(field.nodes))
    return field.nodes.map(value).join(',');

  if (typeof field === 'object') return field.title;
  if (typeof field === 'string' && field.match(/^\d{4}-\d{2}-\d{2}/) /* date YYYY-MM-DD */)
    return new Date(field);

  return field;
}

export function sorterFor(key, ascending = true) {
  return (a, b) => {
    const aValue = value(a[key], key);
    const bValue = value(b[key], key);
    const order = ascending ? 1 : -1;

    // sort null values to the end regardless of order
    if (aValue === null) return 1;
    if (bValue === null) return -1;
    if (aValue < bValue) return -order;
    if (aValue > bValue) return order;

    return 0;
  };
}
