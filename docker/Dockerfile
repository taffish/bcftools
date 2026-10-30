ARG BASE_IMAGE=debian:12-slim@sha256:99c0b25c46d0214d5a2091092e7908907dcaecd6a962cde0ac700acee222b6f3
ARG BCFTOOLS_VERSION=1.25
ARG HTSLIB_VERSION=1.25
ARG BCFTOOLS_SHA256=f96e583d2315998645bb56756f1c8f230c489512db2655b0f623198ebc8a2d99
ARG HTSLIB_SHA256=158c271e4e2986bb2dd11283b640edc10c56695b293df77a109ce99480303730

FROM ${BASE_IMAGE} AS builder
ARG BCFTOOLS_VERSION
ARG HTSLIB_VERSION
ARG BCFTOOLS_SHA256
ARG HTSLIB_SHA256
ENV DEBIAN_FRONTEND=noninteractive
ENV LD_LIBRARY_PATH=/opt/bcftools/lib
ENV BCFTOOLS_PLUGINS=/opt/bcftools/libexec/bcftools

# The base digest and upstream source hashes are fixed. Debian package indexes
# remain rolling: package revisions, availability and the resulting image may
# change. This is not a fully reproducible OS snapshot. Never bypass checksums
# or silently select another upstream release when a dependency disappears.
RUN apt-get -o Acquire::Retries=3 update \
 && apt-get -o Acquire::Retries=3 install -y --no-install-recommends \
      build-essential ca-certificates curl libbz2-dev libcurl4-gnutls-dev \
      libdeflate-dev libgsl-dev liblzma-dev libssl-dev zlib1g-dev \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /tmp/build
RUN curl -fsSL --retry 3 "https://github.com/samtools/htslib/releases/download/${HTSLIB_VERSION}/htslib-${HTSLIB_VERSION}.tar.bz2" -o htslib.tar.bz2 \
 && echo "${HTSLIB_SHA256}  htslib.tar.bz2" | sha256sum -c - \
 && tar -xjf htslib.tar.bz2 \
 && curl -fsSL --retry 3 "https://github.com/samtools/bcftools/releases/download/${BCFTOOLS_VERSION}/bcftools-${BCFTOOLS_VERSION}.tar.bz2" -o bcftools.tar.bz2 \
 && echo "${BCFTOOLS_SHA256}  bcftools.tar.bz2" | sha256sum -c - \
 && tar -xjf bcftools.tar.bz2

WORKDIR /tmp/build/htslib-${HTSLIB_VERSION}
RUN ./configure --prefix=/opt/bcftools \
 && make -j"$(nproc)" && make install
WORKDIR /tmp/build/bcftools-${BCFTOOLS_VERSION}
RUN ./configure --prefix=/opt/bcftools --with-htslib=/opt/bcftools \
      --with-bcf-plugin-dir=/opt/bcftools/libexec/bcftools \
      --with-bcf-plugin-path=/opt/bcftools/libexec/bcftools --enable-libgsl \
 && make -j"$(nproc)" && make install \
 && mkdir -p /opt/bcftools/share/licenses/bcftools /opt/bcftools/share/licenses/htslib \
 && install -m 0644 LICENSE /opt/bcftools/share/licenses/bcftools/LICENSE \
 && install -m 0644 "/tmp/build/htslib-${HTSLIB_VERSION}/LICENSE" /opt/bcftools/share/licenses/htslib/LICENSE \
 && rm -rf /opt/bcftools/include /opt/bcftools/lib/pkgconfig \
 && find /opt/bcftools/lib -type f -name '*.a' -delete

# roh-viz already supports embedding local files with these upstream filenames.
# Pin the browser assets; no rewriting of upstream HTML or scientific code.
WORKDIR /opt/bcftools/share/roh-viz
RUN curl -fsSL --retry 3 https://cdn.jsdelivr.net/npm/d3@7.9.0/dist/d3.min.js -o d3.v7.min.js \
 && echo 'f2094bbf6141b359722c4fe454eb6c4b0f0e42cc10cc7af921fc158fceb86539  d3.v7.min.js' | sha256sum -c - \
 && curl -fsSL --retry 3 https://cdnjs.cloudflare.com/ajax/libs/pako/2.0.4/pako.min.js -o pako.min.js \
 && echo '83a0cef96bef8fd0b1ae3d260bd2cfa992d821820d435f54fcf274d09726379d  pako.min.js' | sha256sum -c - \
 && curl -fsSL --retry 3 https://raw.githubusercontent.com/d3/d3/v7.9.0/LICENSE -o d3-LICENSE \
 && echo '3e6849627f74ff73c257a3ae1efb574015d94fc1035c05ec3c15805165efcbc4  d3-LICENSE' | sha256sum -c - \
 && curl -fsSL --retry 3 https://raw.githubusercontent.com/nodeca/pako/2.0.4/LICENSE -o pako-LICENSE \
 && echo 'a04665b3b2de56c66730c1f720f528175739e4104f79073614aa611da1e85539  pako-LICENSE' | sha256sum -c -

FROM ${BASE_IMAGE}
ENV DEBIAN_FRONTEND=noninteractive
# OS repositories and transitive PyPI dependencies are not a snapshot. Direct
# Python package versions are fixed, but rebuilding may resolve newer indirect
# dependencies. Revalidate both architectures; never weaken failed smoke tests.
RUN apt-get -o Acquire::Retries=3 update \
 && apt-get -o Acquire::Retries=3 install -y --no-install-recommends \
      ca-certificates gzip libbz2-1.0 libcurl3-gnutls libdeflate0 libgsl27 \
      liblzma5 libssl3 perl python3 python3-venv wget zlib1g \
 && rm -rf /var/lib/apt/lists/* \
 && python3 -m venv /opt/python \
 && /opt/python/bin/pip install --no-cache-dir gffutils==0.13 numpy==1.26.4 matplotlib==3.8.4 \
 && site=/opt/python/lib/python3.11/site-packages \
 && rm -rf "$site"/pip "$site"/pip-*.dist-info "$site"/setuptools "$site"/setuptools-*.dist-info

COPY --from=builder /opt/bcftools /opt/bcftools
COPY docker/bcftools-smoke.sh /opt/bcftools/share/testdata/bcftools-smoke.sh
ENV PATH=/opt/python/bin:/opt/bcftools/bin:${PATH}
ENV LD_LIBRARY_PATH=/opt/bcftools/lib
ENV BCFTOOLS_PLUGINS=/opt/bcftools/libexec/bcftools

# Explicit file modes avoid builder-dependent COPY permission behavior.
# Build-time checks are small, offline and architecture-neutral: no rendering,
# service startup, timing assertion or production-scale input belongs here.
RUN chmod 0755 /opt/bcftools/share/testdata/bcftools-smoke.sh \
 && /opt/bcftools/share/testdata/bcftools-smoke.sh identity \
 && /opt/bcftools/share/testdata/bcftools-smoke.sh plugin \
 && /opt/bcftools/share/testdata/bcftools-smoke.sh index
WORKDIR /tmp
ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=bcftools
