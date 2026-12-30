FROM fedora:latest

WORKDIR /workspace

RUN dnf install --assumeyes \
        ca-certificates \
        curl \
        diffutils \
        dpkg-dev \
        file \
        git \
        gnupg \
        make \
        nodejs \
        npm \
        python3 \
    && dnf clean all

RUN set -eux; \
    mkdir -p /opt/bin; \
    curl --fail --location --retry 3 \
        https://github.com/AppImage/appimagetool/releases/latest/download/appimagetool-x86_64.AppImage \
        --output /opt/bin/appimagetool; \
    chmod +x /opt/bin/appimagetool

ENV APPIMAGE_EXTRACT_AND_RUN=1 \
    APPIMAGE_TOOL=/opt/bin/appimagetool
