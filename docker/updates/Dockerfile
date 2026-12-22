ARG BASE_IMAGE=alpine:3.25
FROM ${BASE_IMAGE} AS packages
ARG RUNTIME_USER=root
USER root
RUN if command -v apk >/dev/null; then \
        apk upgrade --no-cache; \
    else \
        apt-get update -o APT::Update::Error-Mode=any \
        && DEBIAN_FRONTEND=noninteractive apt-get install -y --only-upgrade --no-install-recommends login passwd \
        && rm -rf /var/lib/apt/lists/*; \
    fi
USER ${RUNTIME_USER}

# MariaDB 11.4.14 inclui gosu 1.20 compilado com Go 1.24.6.
FROM golang:1.27.5-alpine AS gosu
WORKDIR /src
ADD --checksum=sha256:207a2045e890d3ca3326027c5f585733085960b401a49dbc00e3bb628c054cf8 https://codeload.github.com/tianon/gosu/tar.gz/refs/tags/1.20 /tmp/gosu.tar.gz
RUN tar xzf /tmp/gosu.tar.gz --strip-components=1 \
    && CGO_ENABLED=0 go build -mod=readonly -trimpath -o /gosu .

FROM packages AS database
COPY --from=gosu /gosu /usr/local/bin/gosu
RUN gosu nobody true

FROM packages AS runtime
