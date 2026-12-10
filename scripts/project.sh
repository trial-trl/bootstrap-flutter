#!/bin/sh
# The identity of the project, read by the build and packaging scripts.
# `yarn rename "<Title>" <id>` changes it here and in the platforms.
# shellcheck disable=SC2034

# the name of the executable and of the packages (.tar.gz, .deb, AppImage)
APP_SLUG="app"
# the id of the app in the stores and in the systems (Android, iOS, Linux, MSIX)
APP_ID="com.trialent.app"
# the name shown to the user
APP_TITLE="App"
APP_DESCRIPTION="Projeto Flutter da TRIAL"
APP_HOMEPAGE="https://trialent.com"
APP_MAINTAINER="TRIAL"
