ARG BCFTOOLS_VERSION=1.24
ARG HTSLIB_VERSION=1.24
ARG BCFTOOLS_SHA256=8caddc22610ee2851666047c859bb91da0c1e32d0c2ec553db6f153ad130e46f
ARG HTSLIB_SHA256=28a8de191381c7a97a35675ceac76fa1ea95e7b678d6a2e9d600a7874e4077de

FROM debian:12-slim AS builder

ENV DEBIAN_FRONTEND=noninteractive
ARG BCFTOOLS_VERSION
ARG HTSLIB_VERSION
ARG BCFTOOLS_SHA256
ARG HTSLIB_SHA256
ENV LD_LIBRARY_PATH=/opt/bcftools/lib
ENV BCFTOOLS_PLUGINS=/opt/bcftools/libexec/bcftools

RUN set -eux; \
    for attempt in 1 2 3; do \
      if apt-get -o Acquire::Retries=3 update \
       && apt-get -o Acquire::Retries=3 install -y --no-install-recommends \
            build-essential \
            ca-certificates \
            curl \
            libbz2-dev \
            libcurl4-gnutls-dev \
            libdeflate-dev \
            libgsl-dev \
            liblzma-dev \
            libssl-dev \
            zlib1g-dev; then \
        break; \
      fi; \
      if [ "$attempt" = "3" ]; then exit 1; fi; \
      apt-get clean; \
      rm -rf /var/lib/apt/lists/*; \
      sleep 5; \
    done; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /tmp/build

RUN curl -fsSL "https://github.com/samtools/htslib/releases/download/${HTSLIB_VERSION}/htslib-${HTSLIB_VERSION}.tar.bz2" \
      -o htslib.tar.bz2 \
 && echo "${HTSLIB_SHA256}  htslib.tar.bz2" | sha256sum -c - \
 && tar -xjf htslib.tar.bz2 \
 && curl -fsSL "https://github.com/samtools/bcftools/releases/download/${BCFTOOLS_VERSION}/bcftools-${BCFTOOLS_VERSION}.tar.bz2" \
      -o bcftools.tar.bz2 \
 && echo "${BCFTOOLS_SHA256}  bcftools.tar.bz2" | sha256sum -c - \
 && tar -xjf bcftools.tar.bz2

WORKDIR /tmp/build/htslib-${HTSLIB_VERSION}

RUN ./configure --prefix=/opt/bcftools \
 && make -j"$(nproc)" \
 && make install

WORKDIR /tmp/build/bcftools-${BCFTOOLS_VERSION}

RUN ./configure \
      --prefix=/opt/bcftools \
      --with-htslib=/opt/bcftools \
      --with-bcf-plugin-dir=/opt/bcftools/libexec/bcftools \
      --with-bcf-plugin-path=/opt/bcftools/libexec/bcftools \
      --enable-libgsl \
 && make -j"$(nproc)" \
 && make install \
 && /opt/bcftools/bin/bcftools --version 2>&1 | grep -Fx "bcftools ${BCFTOOLS_VERSION}" >/dev/null \
 && /opt/bcftools/bin/bcftools --version 2>&1 | grep -Fx "Using htslib ${HTSLIB_VERSION}" >/dev/null \
 && /opt/bcftools/bin/bcftools polysomy -h 2>&1 | grep -F "bcftools polysomy" >/dev/null \
 && /opt/bcftools/bin/bcftools cnv -h 2>&1 | grep -F "bcftools cnv" >/dev/null \
 && /opt/bcftools/bin/bcftools norm -h 2>&1 | grep -F -- "--no-realign" >/dev/null \
 && /opt/bcftools/bin/bcftools csq -h 2>&1 | grep -F -- "--greedy" >/dev/null \
 && /opt/bcftools/bin/bcftools plugin -l | grep -Fx "trio-dnm3" >/dev/null \
 && ! /opt/bcftools/bin/bcftools plugin -l | grep -Fx "trio-dnm2" >/dev/null \
 && /opt/bcftools/bin/bgzip --help >/dev/null \
 && /opt/bcftools/bin/tabix --help >/dev/null \
 && /opt/bcftools/bin/htsfile --help >/dev/null \
 && /opt/bcftools/bin/annot-tsv --help 2>&1 | grep -Fx "Version: ${HTSLIB_VERSION}" >/dev/null \
 && /opt/bcftools/bin/ref-cache 2>&1 | grep -F "ref-cache [options]" >/dev/null \
 && rm -rf /opt/bcftools/include /opt/bcftools/lib/pkgconfig \
 && find /opt/bcftools/lib -type f -name '*.a' -delete

RUN mkdir -p \
      /opt/bcftools/share/licenses/bcftools \
      /opt/bcftools/share/licenses/htslib \
 && install -m 0644 LICENSE /opt/bcftools/share/licenses/bcftools/LICENSE \
 && install -m 0644 "/tmp/build/htslib-${HTSLIB_VERSION}/LICENSE" \
      /opt/bcftools/share/licenses/htslib/LICENSE

FROM debian:12-slim

ENV DEBIAN_FRONTEND=noninteractive
ARG BCFTOOLS_VERSION
ARG HTSLIB_VERSION

RUN set -eux; \
    for attempt in 1 2 3; do \
      if apt-get -o Acquire::Retries=3 update \
       && apt-get -o Acquire::Retries=3 install -y --no-install-recommends \
            ca-certificates \
            gzip \
            libbz2-1.0 \
            libcurl3-gnutls \
            libdeflate0 \
            libgsl27 \
            liblzma5 \
            libssl3 \
            perl \
            python3 \
            python3-venv \
            wget \
            zlib1g; then \
        break; \
      fi; \
      if [ "$attempt" = "3" ]; then exit 1; fi; \
      apt-get clean; \
      rm -rf /var/lib/apt/lists/*; \
      sleep 5; \
    done; \
    rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /opt/python \
 && /opt/python/bin/pip install --no-cache-dir --upgrade pip setuptools wheel \
 && /opt/python/bin/pip install --no-cache-dir \
      gffutils==0.13 \
      numpy==1.26.4 \
      matplotlib==3.8.4 \
 && site=/opt/python/lib/python3.11/site-packages \
 && rm -rf \
      "$site"/pip "$site"/pip-*.dist-info \
      "$site"/setuptools "$site"/setuptools-*.dist-info \
      "$site"/wheel "$site"/wheel-*.dist-info

COPY --from=builder /opt/bcftools /opt/bcftools

ENV PATH=/opt/python/bin:/opt/bcftools/bin:${PATH}
ENV LD_LIBRARY_PATH=/opt/bcftools/lib
ENV BCFTOOLS_PLUGINS=/opt/bcftools/libexec/bcftools

RUN set -eux; \
    bcftools --help 2>&1 | grep -F "Program: bcftools" >/dev/null; \
    bcftools --version 2>&1 | grep -Fx "bcftools ${BCFTOOLS_VERSION}" >/dev/null; \
    bcftools --version 2>&1 | grep -Fx "Using htslib ${HTSLIB_VERSION}" >/dev/null; \
    bcftools polysomy -h 2>&1 | grep -F "bcftools polysomy" >/dev/null; \
    bcftools cnv -h 2>&1 | grep -F "bcftools cnv" >/dev/null; \
    bcftools norm -h 2>&1 | grep -F -- "--no-realign" >/dev/null; \
    bcftools csq -h 2>&1 | grep -F -- "--greedy" >/dev/null; \
    bcftools plugin -l | grep -Fx "trio-dnm3" >/dev/null; \
    if bcftools plugin -l | grep -Fx "trio-dnm2" >/dev/null; then exit 1; fi; \
    for executable in annot-tsv color-chrs.pl gff2gff gff2gff.py guess-ploidy.py plot-vcfstats plot-roh.py ref-cache roh-viz run-roh.pl vcfutils.pl vrfs-variances; do command -v "$executable" >/dev/null; done; \
    annot-tsv --help 2>&1 | grep -Fx "Version: ${HTSLIB_VERSION}" >/dev/null; \
    ref-cache 2>&1 | grep -F "ref-cache [options]" >/dev/null; \
    { roh-viz -h 2>&1 || true; } | grep -F "HTML/JavaScript visualization" >/dev/null; \
    { run-roh.pl -h 2>&1 || true; } | grep -F "convenience wrapper" >/dev/null; \
    python -c "import gffutils, matplotlib, numpy"; \
    printf 'ok\n' | gzip -c | gunzip -c | grep -Fx "ok" >/dev/null; \
    wget --version >/dev/null; \
    bgzip --help >/dev/null; \
    tabix --help >/dev/null; \
    htsfile --help >/dev/null; \
    test -s /opt/bcftools/share/licenses/bcftools/LICENSE; \
    test -s /opt/bcftools/share/licenses/htslib/LICENSE

RUN set -eux; \
    work=/tmp/taf-bcftools-build; \
    mkdir -p "$work"; \
    printf '##fileformat=VCFv4.2\n##contig=<ID=chr1,length=100>\n##FORMAT=<ID=GT,Number=1,Type=String,Description=Genotype>\n#CHROM\tPOS\tID\tREF\tALT\tQUAL\tFILTER\tINFO\tFORMAT\tS1\nchr1\t10\t.\tA\tG\t50\tPASS\t.\tGT\t0/1\n' > "$work/in.vcf"; \
    bcftools +fill-tags "$work/in.vcf" -Ou -- -t AC,AN | bcftools query -f '%INFO/AC\t%INFO/AN\n' > "$work/out.tsv"; \
    test "$(cat "$work/out.tsv")" = "$(printf '1\t2')"; \
    bgzip -c "$work/in.vcf" > "$work/in.vcf.gz"; \
    tabix -p vcf "$work/in.vcf.gz"; \
    bcftools view -H "$work/in.vcf.gz" | grep -F "chr1" >/dev/null; \
    test -s "$work/in.vcf.gz.tbi"; \
    rm -rf "$work"

WORKDIR /root

ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=bcftools
