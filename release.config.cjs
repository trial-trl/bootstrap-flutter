// The version lives only in the tag `vX.Y.Z` (no CHANGELOG.md, no version in
// pubspec.yaml nor package.json): the Conventional Commits since the last tag
// give the next one, and the GitHub Release carries the notes by type. The
// builds read it with scripts/release/version.sh.
module.exports = {
  branches: ['main', 'master'],
  tagFormat: 'v${version}',
  plugins: [
    '@semantic-release/commit-analyzer',
    '@semantic-release/release-notes-generator',
    [
      '@semantic-release/github',
      {
        successComment: false,
        failComment: false,
        failTitle: false,
        releasedLabels: false,
      },
    ],
  ],
}
