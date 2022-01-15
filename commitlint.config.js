const scopes = {
  app: {},
  library: {},
  authentication: {},
  settings: {},
};

module.exports = {
  extends: ["@commitlint/config-conventional"],
  parserPreset: {
    parserOpts: {
      issuePrefixes: ["STC-"],
    },
  },
  rules: {
    "scope-enum": [2, "always", Object.keys(scopes)],
    "references-empty": [2, "never"],
    "header-max-length": [2, "always", 72],
    "subject-case": [
      2,
      "never",
      ["sentence-case", "start-case", "pascal-case", "upper-case"],
    ],
    "type-enum": [
      2,
      "always",
      [
        "build",
        "chore",
        "ci",
        "docs",
        "feat",
        "fix",
        "perf",
        "refactor",
        "revert",
        "style",
        "test",
        "wip",
      ],
    ],
  },
  prompt: {
    questions: {
      type: {
        description: "Select the type of change that you're committing",
        enum: {
          feat: {
            description: "✨ A new feature",
            title: "Features",
          },
          fix: {
            description: "🐛 A bug fix",
            title: "Bug Fixes",
          },
          docs: {
            description: "📚 Documentation only changes",
            title: "Documentation",
          },
          style: {
            description:
              "💎 Changes that do not affect the meaning of the code (white-space, formatting, missing semi-colons, etc)",
            title: "Styles",
          },
          refactor: {
            description:
              "📦 A code change that neither fixes a bug nor adds a feature",
            title: "Code Refactoring",
          },
          perf: {
            description: "🚀 A code change that improves performance",
            title: "Performance Improvements",
          },
          test: {
            description: "🚨 Adding missing tests or correcting existing tests",
            title: "Tests",
          },
          build: {
            description:
              "🛠 Changes that affect the build system or external dependencies (example scopes: gulp, broccoli, npm)",
            title: "Builds",
          },
          ci: {
            description:
              "⚙️ Changes to our CI configuration files and scripts (example scopes: Travis, Circle, BrowserStack, SauceLabs)",
            title: "Continuous Integrations",
          },
          chore: {
            description: "♻️ Other changes that don't modify src or test files",
            title: "Chores",
          },
          revert: {
            description: "🗑 Reverts a previous commit",
            title: "Reverts",
          },
          wip: {
            description: "🚧 Work in progress",
            title: "WIP",
          },
        },
      },
    },
  },
};
