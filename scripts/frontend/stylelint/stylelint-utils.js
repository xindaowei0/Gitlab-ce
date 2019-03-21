const stylelint = require('stylelint');
const md5 = require('md5');

module.exports.createPropertiesHashmap = (
  ruleRoot,
  result,
  ruleName,
  messages,
  selectorGroups,
  addSelectors,
) => {
  ruleRoot.walkRules(rule => {
    const selector = rule.selector;
    if (
      rule != undefined &&
      rule.parent != undefined &&
      rule.parent.type != 'atrule' &&
      !(
        selector.includes('-webkit-') ||
        selector.includes('-moz-') ||
        selector.includes('-o-') ||
        selector.includes('-ms-') ||
        selector.includes(':')
      )
    ) {
      let cssArray = [];
      rule.nodes.forEach(function(property) {
        const { prop, value } = property;
        let propval = '';
        if (property != undefined && value != undefined) {
          if (property.important) {
            propval = prop + value + '!important';
          } else {
            propval = prop + value;
          }
          cssArray.push(propval);
        }
      });

      cssArray = cssArray.sort();
      const cssContent = cssArray.toString();

      if (cssContent) {
        const hashValue = md5(cssContent);
        const selObj = selectorGroups[hashValue];
        if (selObj) {
          if (selectorGroups[hashValue].selectors.indexOf(selector) == -1) {
            const lastSelector =
              selectorGroups[hashValue].selectors[selectorGroups[hashValue].selectors.length - 1];

            if (messages) {
              stylelint.utils.report({
                result,
                ruleName,
                message: messages.expected(selector, lastSelector),
                node: rule,
                word: rule.node,
              });
            }

            if (addSelectors) {
              selectorGroups[hashValue].selectors.push(selector);
            }
          }
        } else if (addSelectors) {
          selectorGroups[hashValue] = {
            selectors: [selector],
          };
        }
      }
    }
  });
};
