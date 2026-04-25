FROM ubuntu:24.04

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN apt-get update \
    && apt-get install -y --no-install-recommends bash \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

COPY scripts/build-offline-bundle.sh /usr/local/bin/build-offline-bundle.sh

RUN chmod +x /usr/local/bin/build-offline-bundle.sh

ENTRYPOINT ["/usr/local/bin/build-offline-bundle.sh"]
