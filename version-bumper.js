const yaml = require("js-yaml");

module.exports = function(file) {
  return {
    readVersion: function(contents) {
      const y = yaml.load(contents);
      return `${y.major}.${y.minor}.${y.patch}`;
    },
    writeVersion: function(contents, version) {
      let y = yaml.load(contents);
      version = version.split("-");
      const semver = version[0].split(".");
      y.major = semver[0];
      y.minor = semver[1];
      y.patch = semver[2] + (version[1] ? `-${version[1]}` : "");
      y = yaml.dump(y, {
        indent: 2,
      });
      return y;
    },
  };
};
