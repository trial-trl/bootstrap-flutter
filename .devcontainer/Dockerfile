FROM mcr.microsoft.com/devcontainers/base:bookworm

# flutter for linux desktop and web (clang, cmake, ninja, gtk; mesa for the
# virtual screen; zenity for the file dialogs), the linux packages (dpkg-deb
# comes with the base, file for linuxdeploy), jdk 17 for the android build
# and chrome for the web; node, docker, gh and the virtual desktop come from
# the dev container features
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates curl gnupg jq unzip xz-utils zip file \
        clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libstdc++-12-dev \
        libcurl4-openssl-dev libgl1-mesa-dri xdg-user-dirs zenity \
        openjdk-17-jdk-headless \
    && curl -fsSL https://dl.google.com/linux/linux_signing_key.pub \
        | gpg --dearmor -o /usr/share/keyrings/google-chrome.gpg \
    && echo "deb [arch=amd64 signed-by=/usr/share/keyrings/google-chrome.gpg] https://dl.google.com/linux/chrome/deb/ stable main" \
        > /etc/apt/sources.list.d/google-chrome.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends google-chrome-stable \
    && rm -rf /var/lib/apt/lists/*

ENV JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64 \
    ANDROID_HOME=/opt/android-sdk \
    ANDROID_SDK_ROOT=/opt/android-sdk \
    CHROME_EXECUTABLE=/usr/bin/google-chrome
ENV PATH=$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH

# android sdk owned by the dev user, so gradle can download the ndk and the
# platforms it asks for
ARG ANDROID_CMDLINE_TOOLS_VERSION=16111833
RUN mkdir -p $ANDROID_HOME/cmdline-tools \
    && curl -fsSL -o /tmp/cmdline-tools.zip \
        "https://dl.google.com/android/repository/commandlinetools-linux-${ANDROID_CMDLINE_TOOLS_VERSION}_latest.zip" \
    && unzip -q /tmp/cmdline-tools.zip -d /tmp \
    && mv /tmp/cmdline-tools $ANDROID_HOME/cmdline-tools/latest \
    && rm /tmp/cmdline-tools.zip \
    && yes | sdkmanager --licenses > /dev/null \
    && sdkmanager --install "platform-tools" "platforms;android-36" "build-tools;36.0.0" > /dev/null \
    && chown -R vscode:vscode $ANDROID_HOME

# fvm installs the flutter of .fvmrc in ~/fvm, kept in a volume
ARG FVM_VERSION=4.3.2
RUN curl -fsSL "https://github.com/leoafarias/fvm/releases/download/${FVM_VERSION}/fvm-${FVM_VERSION}-linux-x64.tar.gz" \
        | tar -xz -C /opt \
    && ln -s /opt/fvm/fvm /usr/local/bin/fvm

# mount points of the volumes, created here so new volumes belong to the dev user
RUN mkdir -p /home/vscode/fvm /home/vscode/.pub-cache /home/vscode/.gradle /home/vscode/.claude /home/vscode/.config/gh \
    && chown -R vscode:vscode /home/vscode

ENV PATH=/home/vscode/fvm/default/bin:/home/vscode/.pub-cache/bin:$PATH

# login shells rebuild the PATH from /etc/profile
RUN echo 'export PATH="/home/vscode/fvm/default/bin:/home/vscode/.pub-cache/bin:/opt/android-sdk/cmdline-tools/latest/bin:/opt/android-sdk/platform-tools:$PATH"' \
        > /etc/profile.d/flutter-tools.sh
