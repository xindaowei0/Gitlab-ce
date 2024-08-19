import { pick, has } from 'lodash';
import { __, sprintf } from '~/locale';

export const mapPickedProperties = (source, properties = []) => {
  if (!source) {
    return {};
  }

  if (properties.length === 0) {
    return source;
  }

  const missingOnSourceProperties = properties.reduce((acc, property) => {
    if (!has(source, property)) {
      acc.push(
        sprintf(__('%{property} does not exist on object. Please provide valid property list'), {
          property,
        }),
      );
    }

    return acc;
  }, []);

  if (missingOnSourceProperties.length) {
    throw new Error(missingOnSourceProperties.join('\n'));
  }

  return pick(source, properties);
};

export const searchInProperties = ({ items = [], properties = [], searchQuery = '' } = {}) => {
  if (!items || items.length === 0) {
    return [];
  }

  if (searchQuery === '') {
    return items;
  }

  const containsValue = (value) => value.toLowerCase().includes(searchQuery.toLowerCase());

  return items.filter((item) => {
    const reducedSource = mapPickedProperties(item, properties);

    return Object.values(reducedSource).some((value) => containsValue(value));
  });
};
