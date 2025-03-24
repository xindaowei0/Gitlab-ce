export const isMultiDomainEnabled = () => {
  return gon?.dot_com === true && gon?.features?.webIdeMultiDomain === true;
};
