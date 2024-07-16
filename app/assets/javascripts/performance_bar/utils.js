export const validateInfoSectionItemsProp = (items = []) => {
  if (typeof items !== 'object') return false;
  if (items.length === 0) return true;

  return items.every((item) => {
    const keys = Object.keys(item);
    return keys.includes('value') && keys.includes('property');
  });
};
