import { intersection } from 'underscore';

export function getMilestone() {
  return null;
}

export function intersectionArrayById(items = []) {
  const idArray = items.map(item => item.map(i => i.id));
  const idMap = items.reduce((acc, item) => {
    const obj = acc;
    item.forEach(i => {
      obj[i.id] = i;
    });
    return obj;
  }, {});

  const intersectedArray = intersection(...idArray);

  return intersectedArray.map(id => idMap[id]);
}

export default {
  getMilestone,
};
