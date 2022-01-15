const updater = require("./version-bumper.js");

const file = "version.yml";

module.exports = {
  bumpFiles: [
    {
      filename: file,
      updater: updater(file),
    },
  ],
  packageFiles: [
    {
      filename: file,
      updater: updater(file),
    },
  ],
};
