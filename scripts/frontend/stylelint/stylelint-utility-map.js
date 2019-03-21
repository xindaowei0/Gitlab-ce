const sass = require('node-sass');
const postcss = require('postcss');
const fs = require('fs');

const utils = require('./stylelint-utils');
const utlityFilePath = './app/assets/stylesheets/utility_classes.scss';

//
// This takes the utility_classes.scss and based on that it will create
// a JS based hash map (saved in utility-classes-map.js) of the different values in the utility classes
//
sass.render(
  {
    file: utlityFilePath,
  },
  (err, result) => {
    if (err) console.error('Error ', err);

    const cssResult = result.css.toString();

    // We just use postcss to create a CSS tree
    postcss([])
      .process(cssResult, {
        // This supresses a postcss warning
        from: undefined,
      })
      .then(result => {
        const selectorGroups = {};
        utils.createPropertiesHashmap(result.root, result, null, null, selectorGroups, true);

        fs.writeFile(
          './scripts/frontend/stylelint/utility-classes-map.js',
          `module.exports = ${JSON.stringify(selectorGroups)};`,
          function(err) {
            if (err) {
              return console.log(err);
            }

            console.log('The file was saved!');
          },
        );
      });
  },
);
