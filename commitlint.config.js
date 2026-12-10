const fs = require('fs')
const path = require('path')

// First-level folders: a new feature, module or package becomes a valid
// scope as soon as its folder exists.
const dirs = (...segments) => {
  const dir = path.join(__dirname, ...segments)
  if (!fs.existsSync(dir)) return []
  return fs
    .readdirSync(dir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory() && entry.name !== 'generated')
    .map((entry) => entry.name)
}

const scopes = {
  generic: [
    'api',
    'app',
    'config',
    'core',
    'db',
    'deps',
    'env',
    'i18n',
    'routing',
    'theme',
    'modules',
    'features',
    'packages',
    'shared',
  ],
  layers: ['domain', 'application', 'data', 'infra', 'drift', 'presentation', 'ui'],
  chore: ['release', 'dev-quality'],
  scripts: ['scripts', 'bootstrap', 'dev'],
  docs: ['readme', 'agents', 'memory-bank'],
  ci: ['github'],
  build: ['docker', 'shell', 'web', 'windows', 'linux', 'macos', 'android', 'ios', 'fastlane'],
  test: ['unit', 'integration', 'e2e'],
  modules: dirs('lib', 'app', 'modules'),
  features: dirs('lib', 'app', 'features'),
  packages: dirs('packages'),
}
const unique = (list) => [...new Set(list)]
const codeScopes = unique([
  ...scopes.generic,
  ...scopes.layers,
  ...scopes.modules,
  ...scopes.features,
  ...scopes.packages,
])

// Several scopes separated by a comma are accepted too: `feat(note,drift)`.
const withMultiple = (list) => {
  const names = unique(list.filter((scope) => scope !== null)).join('|')
  return [...list, new RegExp(`^(${names})(,(${names}))+$`)]
}
scopes.all = unique(Object.values(scopes).flat(1))

const selectiveScope = {
  feat: withMultiple(codeScopes),
  fix: withMultiple(codeScopes),
  docs: withMultiple([null, ...scopes.all]),
  style: withMultiple([null, ...scopes.all]),
  refactor: withMultiple([null, ...scopes.all]),
  perf: withMultiple(scopes.all),
  test: withMultiple([...scopes.build, ...scopes.test, ...codeScopes]),
  build: withMultiple([null, ...scopes.build, 'deps']),
  ci: withMultiple([null, ...scopes.ci]),
  chore: withMultiple([null, ...scopes.all]),
  revert: withMultiple([null, ...scopes.all]),
}

const types = {
  feat: ['Features', 'A new feature'],
  fix: ['Bug Fixes', 'A bug fix'],
  docs: ['Documentation', 'Documentation only changes'],
  style: ['Styles', 'Changes that do not affect the meaning of the code'],
  refactor: ['Code Refactoring', 'A code change that neither fixes a bug nor adds a feature'],
  perf: ['Performance Improvements', 'A code change that improves performance'],
  test: ['Tests', 'Adding missing tests or correcting existing tests'],
  build: ['Builds', 'Changes that affect the build system or external dependencies'],
  ci: ['Continuous Integrations', 'Changes to the CI configuration files and scripts'],
  chore: ['Chores', "Other changes that don't modify src or test files"],
  revert: ['Reverts', 'Reverts a previous commit'],
}

// https://commitlint.js.org/reference/configuration.html
module.exports = {
  extends: ['@commitlint/config-conventional'],
  plugins: ['selective-scope'],
  rules: {
    'selective-scope': [2, 'always', selectiveScope],
    'type-enum': [2, 'always', Object.keys(types)],
    'scope-enum': [2, 'always', scopes.all],
    'header-max-length': [2, 'always', 100],
    'subject-case': [2, 'never', ['sentence-case', 'start-case', 'pascal-case', 'upper-case']],
  },
  prompt: {
    settings: {
      enableMultipleScopes: true,
      scopeEnumSeparator: ',',
    },
    questions: {
      type: {
        description: "Select the type of change that you're committing",
        enum: Object.fromEntries(
          Object.entries(types).map(([type, [title, description]]) => [type, { title, description }]),
        ),
      },
    },
  },
}
