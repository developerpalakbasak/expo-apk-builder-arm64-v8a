FROM node:20-bookworm

# 1. Install Java (JDK 17) and required tools
RUN apt-get update && apt-get install -y \
    openjdk-17-jdk \
    wget \
    unzip \
    git \
    && rm -rf /var/lib/apt/lists/*

# 2. Set Java Environment Variables
ENV JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
ENV PATH=$JAVA_HOME/bin:$PATH

# 3. Set Android SDK Environment Variables
ENV ANDROID_HOME=/opt/android-sdk
ENV PATH=$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH

# 4. Download and Install Android Command Line Tools
RUN mkdir -p $ANDROID_HOME/cmdline-tools && \
    wget -q https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip -O android-tools.zip && \
    unzip -q android-tools.zip -d $ANDROID_HOME/cmdline-tools && \
    rm android-tools.zip && \
    mv $ANDROID_HOME/cmdline-tools/cmdline-tools $ANDROID_HOME/cmdline-tools/latest

# 5. Accept Android licenses and install Build Tools and Platforms (Expo usually requires Android 34)
RUN yes | sdkmanager --licenses && \
    sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0"

# 6. Set working directory
WORKDIR /app

# 7. Copy project files (respects .dockerignore)
COPY . .

# 8. Install node modules
RUN npm install

# 9. Default command to run the build script
CMD ["node", "build.js"]
