export const findSelectedOptionValueByLabel = (options, selectedOption) => options.find((option) => option.label === selectedOption)?.value;
