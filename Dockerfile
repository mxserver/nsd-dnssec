# syntax=docker/dockerfile:1

FROM alpine:3.25 AS build

ARG NSD_VERSION=4.15.4
ARG NSD_SHA256=74a095fdb774a157c8aec9009e440fc3d2ba94c4372ae9ed86588c1719d1df2f

RUN apk add --no-cache \
      build-base \
      gnupg \
      libevent-dev \
      openssl-dev

WORKDIR /build

# NLnet Labs release signing key G2, https://nlnetlabs.nl/signing-keys/
# 2310 1869 0C4D 903E F419  146A A144 323D EAAC DF45
COPY keys/nlnetlabs-releases-g2.asc .

RUN wget -q "https://www.nlnetlabs.nl/downloads/nsd/nsd-${NSD_VERSION}.tar.gz" \
            "https://www.nlnetlabs.nl/downloads/nsd/nsd-${NSD_VERSION}.tar.gz.asc" \
 && echo "${NSD_SHA256}  nsd-${NSD_VERSION}.tar.gz" | sha256sum -c - \
 && gpg --dearmor -o release.gpg nlnetlabs-releases-g2.asc \
 && gpgv --keyring ./release.gpg "nsd-${NSD_VERSION}.tar.gz.asc" "nsd-${NSD_VERSION}.tar.gz" \
 && tar xzf "nsd-${NSD_VERSION}.tar.gz" --strip-components=1

RUN ./configure \
      --disable-dnstap \
      CFLAGS="-O2 -flto=auto -fPIE -U_FORTIFY_SOURCE -D_FORTIFY_SOURCE=2 -fstack-protector-strong -Wformat -Werror=format-security" \
      LDFLAGS="-Wl,-z,now -Wl,-z,relro" \
 && make -j"$(nproc)" \
 && make install DESTDIR=/out \
 && rm -rf /out/var/run /out/tmp


FROM alpine:3.25

LABEL org.opencontainers.image.title="nsd-dnssec" \
      org.opencontainers.image.description="Simple DNS authoritative server with DNSSEC support" \
      org.opencontainers.image.source="https://github.com/mxserver/nsd-dnssec" \
      maintainer="MXServer <admin@msync.work>"

ENV UID=991 GID=991

RUN apk add --no-cache \
      ldns \
      ldns-tools \
      libevent \
      openssl \
      tini

COPY --from=build /out/ /
COPY bin /usr/local/bin

VOLUME /zones /etc/nsd /var/db/nsd
EXPOSE 53 53/udp
CMD ["run.sh"]
