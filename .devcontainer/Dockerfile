FROM mcr.microsoft.com/devcontainers/java:21-bookworm@sha256:92c7b657fb1f93b3ed5e85add2d09df22a009156bf6de609bab398a23e32e8df

ADD --checksum=sha256:b5f0a92df3d0a3fcbbf40e4fae64c7caf99532d291a6f3debb3ccdf9324265da --chmod=644 \
    https://github.com/dpetersanderson/MARS/releases/download/v4.6/Mars.jar /usr/local/lib/mars.jar

RUN printf '#!/bin/sh\nexec java -Djava.awt.headless=true -jar /usr/local/lib/mars.jar "$@"\n' > /usr/local/bin/mars \
    && chmod +x /usr/local/bin/mars
