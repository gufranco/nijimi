FROM mcr.microsoft.com/playwright:v1.66.1-resolute@sha256:07fc423d482c7c7f6d901f2f0ed3b1c8d091210f10d413a4ea03d8d3a24ec8d7

ARG TARGETARCH
ARG PNPM_VERSION=12.31.0
ARG PNPM_SHA256_AMD64=d944b01e5fd762fef32b70e8ffcfbf52ff59d3c4d68f3c0b0122a4d24ca07c6a
ARG PNPM_SHA256_ARM64=5bc2b54b4840527a9490445953c73c15613042f90a17a046aa80d01ea7677327

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN case "${TARGETARCH}" in \
      amd64) arch=x64; sum="${PNPM_SHA256_AMD64}" ;; \
      arm64) arch=arm64; sum="${PNPM_SHA256_ARM64}" ;; \
      *) echo "unsupported architecture ${TARGETARCH}" >&2; exit 1 ;; \
    esac \
 && curl -fsSL -o /tmp/pnpm.tar.gz \
      "https://github.com/pnpm/pnpm/releases/download/v${PNPM_VERSION}/pnpm-linux-${arch}.tar.gz" \
 && echo "${sum}  /tmp/pnpm.tar.gz" | sha256sum --check --strict \
 && mkdir -p /opt/pnpm \
 && tar -xzf /tmp/pnpm.tar.gz -C /opt/pnpm \
 && rm /tmp/pnpm.tar.gz \
 && ln -s "$(find /opt/pnpm -type f -name pnpm -perm -u+x | head -n 1)" /usr/local/bin/pnpm \
 && pnpm --version

RUN apt-get update \
 && apt-get install --yes --no-install-recommends make shellcheck yamllint \
 && rm -rf /var/lib/apt/lists/*

ENV CI=true

RUN mkdir -p /app/node_modules \
 && chown -R 1001:1001 /app

USER 1001:1001

WORKDIR /app
