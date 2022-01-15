# Flutter bootstrap

[![Commitizen friendly](https://img.shields.io/badge/commitizen-friendly-brightgreen.svg)](http://commitizen.github.io/cz-cli/)

## Requirements

- [flutter](https://flutter.dev/)
- [ruby](https://www.ruby-lang.org/)
- [yarn](https://yarnpkg.com/)

### Kickstart

- Install dependencies with `flutter pub get`
- Install dependencies with `yarn install`
- Install dependencies with `bundle install`
- Create `.env` and `.env.test` files, based on `.env.example`

## Available commands

`flutter run` - Run Flutter app

`flutter analyze` - Lint project code

`flutter format` - Format project code

`flutter test` - Run tests

## Generate API client

Put an `api.yaml` file in project's root directory and run `yarn api:generate`. Client code will be available in `lib/openapi`, `doc/openapi` and `test/openapi`. To integrate it with your app, you must follow the `README.md` file on `lib/openapi`

To use any [OpenAPI Generator](https://github.com/OpenAPITools/openapi-generator) command, run `yarn api ...` and follow their [docs](https://openapi-generator.tech/docs/usage)

### Available commands

`yarn api` - Shortcut to OpenAPI Generator CLI

`yarn api:generate` - Generate API code from `api.yaml` file with name `openapi` by default

    Available arguments:

    `--name={api_name}` - Name of the output folder
    `--api={/path/to/api_file.yaml}` - Path to the OpenAPI file

## Predefined actions

You can create scripts to automate actions, like build or deploy, inside `scripts` folder. Many Bash scripts are already available, such as build or deploy

To run any script, just call `sh scripts/path/to/script.sh`

## Guidelines

This project follows [Conventional Commits](https://www.conventionalcommits.org/) specification for commit messages, enforced by [commitizen](https://github.com/commitizen/cz-cli) and [commitlint](https://github.com/conventional-changelog/commitlint) tools

To commit, you **must** use `yarn commit` or `yarn retry` (to reuse message) instead of `git commit`

Follow [bitbucket](https://support.atlassian.com/bitbucket-cloud/docs/resolve-issues-automatically-when-users-push-code/) or [github](https://docs.github.com/en/issues/tracking-your-work-with-issues/linking-a-pull-request-to-an-issue) guidelines to manage issues with commit messages

### Windows support

If developing on Windows machine, you **must** configure `git` to use LF line endings at system level:

    ```console
    git config --system core.autocrlf false
    git config --system core.eol lf
    ```

    or global level:

    ```console
    git config --global core.autocrlf false
    git config --global core.eol lf
    ```

In order to run Bash scripts in local or CI/CD server, you must follow these steps:

1. Install [Git for Windows](https://git-scm.com/download/win)
2. Add `C:\YOUR_GIT_INSTALATION_DIR\bin` to system PATH

### Versioning

Versioning must be done manually, following [SemVer](https://semver.org/)

`sh scripts/fvm.sh show version` - Show current version

`sh scripts/fvm.sh show code` - Show current version code

`sh scripts/fvm.sh bump major` - Increment version by `major` level

`sh scripts/fvm.sh bump minor` - Increment version by `minor` level

`sh scripts/fvm.sh bump patch` - Increment version by `patch` level

`sh scripts/fvm.sh bump apply` - Apply version changes to `pubspec.yaml`

`fvm` stands for **Flutter Version Management**

### Rename app

`sh scripts/rename-app.sh "App Name" com.example.app` - Rename app globally

## Fastlane

### Local

In `fastlane` directory:

1. Create `env.default` after `env.default.example`

In `android` directory:

1. Create `key.properties` after `key.properties.example`
2. Create `local.properties` after `local.properties.example`
3. Put your keystore at `android/key.jks`
4. Put your Play Store credentials at `android/play-store-credentials.json`

### CI/CD

Set any environment variable defined in `fastlane/.env.default.example`, and also the following:

`PLAY_STORE_UPLOAD_KEY`: Base64-encoded Play Store credentials

`SUPPLY_JSON_KEY_DATA`: Base64-encoded keystore

`SIGNING_KEYSTORE_PASSWORD`: Keystore password

`SIGNING_KEYSTORE_FILE`: Keystore file path

`SIGNING_KEY_ALIAS`: Key alias

`SIGNING_KEY_PASSWORD`: Key alias password

## Tests

All tests must be tagged with the filename (without `.dart`) of all related files used in the test

Example: given `lib/calculator.dart`, the test must be tagged with `calculator`

    ```dart
    import 'package:my_app/calculator.dart';
    ...
    test('should sum 2 + 2 and return 4', () {
        final c = Calculator();
        expect(c.sum(2, 2), 4);
    }, tags: "calculator");
    ```

## Used technologies

### Base

- [flutter](https://flutter.dev/)

### For API client SDK generation

- [OpenAPI Generator](https://github.com/OpenAPITools/openapi-generator)

### For project quality

- [@commitlint/config-conventional](https://github.com/conventional-changelog/commitlint/tree/master/@commitlint/config-conventional)
- [@commitlint/cz-commitlint](https://github.com/conventional-changelog/commitlint/tree/master/@commitlint/cz-commitlint)
- [commitizen](https://github.com/commitizen/cz-cli)
- [commitlint](https://github.com/conventional-changelog/commitlint)
- [flutter_dotenv](https://pub.dev/packages/flutter_dotenv)
- [Lefthook](https://github.com/evilmartians/lefthook)

### For tests

- [test](https://pub.dev/packages/test)
- [flutter_test](https://pub.dev/packages/flutter_test)

### For mocking

- [faker](https://pub.dev/packages/faker)

### For automation

- [copyfiles](https://github.com/calvinmetcalf/copyfiles)
- [rimraf](https://github.com/isaacs/rimraf)
- [standard-version](https://github.com/conventional-changelog/standard-version)
