fastlane documentation
================
# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```
xcode-select --install
```

Install _fastlane_ using
```
[sudo] gem install fastlane -NV
```
or alternatively using `brew install fastlane`

# Available Actions
### flutter
```
fastlane flutter
```

### sh_on_root
```
fastlane sh_on_root
```

### fvm
```
fastlane fvm
```

### test
```
fastlane test
```
Runs all the tests
### rename
```
fastlane rename
```
Rename AppName and BundleId
### generate_changelog
```
fastlane generate_changelog
```
Generate changelog

----

## Android
### android validate_key
```
fastlane android validate_key
```
Validate Play Store JSON key
### android dev
```
fastlane android dev
```
Build Android debug
### android apk
```
fastlane android apk
```
Build Android APK release
### android build
```
fastlane android build
```
Build Android App Bundle release
### android firebase_distribution
```
fastlane android firebase_distribution
```
Send pre-release version to Firebase App Distribution trusted testers
### android internal
```
fastlane android internal
```
Submit a new version to the Google Play
### android promote_internal_to_alpha
```
fastlane android promote_internal_to_alpha
```
Promote Internal to Alpha
### android promote_alpha_to_beta
```
fastlane android promote_alpha_to_beta
```
Promote Alpha to Beta
### android promote_beta_to_production
```
fastlane android promote_beta_to_production
```
Promote Beta to Production

----

## iOS
### ios build
```
fastlane ios build
```
Build iOS
### ios upload_testflight
```
fastlane ios upload_testflight
```
Upload to Testflight
### ios upload_release
```
fastlane ios upload_release
```
Upload Release to App Store

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.
More information about fastlane can be found on [fastlane.tools](https://fastlane.tools).
The documentation of fastlane can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
