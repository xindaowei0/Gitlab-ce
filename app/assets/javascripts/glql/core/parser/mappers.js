import { upperFirst, lowerCase, uniqueId } from 'lodash';

const sentenceCase = (str) => upperFirst(lowerCase(str));

const functions = {
  filter: {
    serialize: (fieldName) => fieldName.value,
    execute:
      (fieldName, ...values) =>
      (data) => {
        return {
          nodes: data[fieldName].nodes.filter((node) => {
            return values.includes(node?.title || node);
          }),
        };
      },
  },
};

const fieldAliases = {
  assignee: 'assignees',
  closed: 'closedAt',
  created: 'createdAt',
  confidentiality: 'confidential',
  due: 'dueDate',
  health: 'healthStatus',
  updated: 'updatedAt',
};

export const mapValue = (value) => {
  if (Array.isArray(value)) return value.map(mapValue);
  if (value.type === 'FieldName') return fieldAliases[value.value] || value.value;
  if (value.type === 'FunctionCall') {
    if (!functions[value.name]) throw new Error(`Unknown function: ${value.name}`);
    return functions[value.name].serialize(...value.args);
  }

  return value.value;
};

export const mapToDisplayFields = (value) => {
  if (Array.isArray(value)) return value.map(mapToDisplayFields);
  if (value.type === 'FieldName')
    return { key: fieldAliases[value.value] || value.value, label: sentenceCase(value.value) };
  if (value.type === 'FunctionCall') {
    const args = value.args.map(mapValue);
    const key = uniqueId(`${value.name}_${args.join('_')}`);
    return {
      key,
      label: sentenceCase(`${value.name}(${args.join(', ')})`),
      exec: (data) => {
        const func = functions[value.name];
        if (!func) throw new Error(`Unknown function: ${value.name}`);

        data.nodes.forEach((node) => {
          // eslint-disable-next-line no-param-reassign
          node[key] = func.execute(...args)(node);
        });
      },
    };
  }

  throw new Error(`Unknown value type: ${value?.type}`);
};
