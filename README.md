# BCFtools

BCFtools calls variants and processes VCF and BCF files for filtering, annotation and statistical summaries.

BCFtools is developed by the [BCFtools project](https://www.htslib.org/). [TAFFISH](https://taffish.com) maintains this package and its container images.

> If you find TAFFISH useful in your research, please [cite our paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `bcftools` · `1.25-r1`

📖 **Usage guide** — See how to install and use this version on [TAFFISH Hub](https://taffish.github.io/en/apps/bcftools/1.25-r1/).\
📦 **Container images** — Available on [Docker Hub](https://hub.docker.com/r/taffish/bcftools) and [GHCR](https://github.com/taffish/bcftools/pkgs/container/bcftools).

**[Installation](#installation) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

## What's Included

BCFtools 1.25 includes the `bcftools` command, plugins and HTSlib 1.25 utilities. Put the executable name after the launcher to choose among tools such as these.

- **Variants and files** — `bcftools` is the default for VCF and BCF operations. `bgzip` compresses, `tabix` indexes and `htsfile` identifies file formats.
- **Reports** — `plot-vcfstats` can produce plots with `-P`. The final PDF needs TeX, which is absent. `plot-roh.py` and `roh-viz` cover runs of homozygosity. `roh-viz` can overwrite reports and use the network unless you embed both supplied JavaScript files locally.
- **References** — Supply your own indexed FASTA for reference-dependent work. `ref-cache` can fetch sequences over the network.
- **Annotation and conversion** — `annot-tsv`, `gff2gff`, `gff2gff.py` and `vcfutils.pl` are included. `bcftools plugin -l` lists installed plugins.
- **Other analysis and reporting scripts** — `run-roh.pl`, `color-chrs.pl`, `guess-ploidy.py` and `vrfs-variances`.

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare a supported container backend first.

Container platforms: `linux/amd64`, `linux/arm64`.

```sh
taf update
taf install bcftools 1.25-r1
```

## Quick Start

Run in the directory containing the compressed VCF file `input.vcf.gz`.

```sh
taf-bcftools-v1.25-r1 bcftools view input.vcf.gz
```

The terminal displays the VCF header and records. No output file is specified.

## Usage

### Upstream Changes

BCFtools 1.25 adds `--progress` to view/norm/mpileup, `sort --threads`, additional
`csq --format` fields and `--allow`, and the `+fill-tags` CTX/CpG annotations.
It fixes negated-regex filtering and several normalization, symbolic-allele,
annotation and sample-handling paths. `norm` now updates AC/AN unless disabled
with the upstream option. HTSlib includes input-validation/security and CRAM
improvements. Consult the release notes before interpreting changed results;
packaging smoke is not a scientific validation of every upstream algorithm.

### Install and Command Mode

Run `taf update`, then `taf install bcftools 1.25-r1`.
For a source checkout, use `taf check` and `taf build`; the generated wrapper is
`target/taf-bcftools-v1.25-r1`. `taf run -b docker -- --version` is a development
probe, not a substitute for the built-wrapper checks.

```sh
taf-bcftools --help
taf-bcftools -- --version
taf-bcftools bcftools view input.vcf.gz
taf-bcftools bcftools filter -i '"QUAL>=30"' input.vcf.gz -Oz -o filtered.vcf.gz
taf-bcftools bcftools index filtered.vcf.gz
taf-bcftools bcftools +fill-tags input.vcf.gz -Oz -o tagged.vcf.gz -- -t AC,AN,AF
taf-bcftools bgzip -c input.vcf > input.vcf.gz
taf-bcftools tabix -p vcf input.vcf.gz
```

This is a thin container wrapper. The first non-option word selects an executable;
use `bcftools view`, not `view`. TAFFISH arguments are shell expressions: retain
literal inner quotes around a path with spaces (`'"input with spaces.vcf"'`) or
an expression containing shell operators. Do not interpolate untrusted text as
shell code. `--compile` shows the resulting command before execution.

### Plots and Offline HTML

```sh
taf-bcftools bcftools stats input.vcf.gz > stats.vchk
taf-bcftools plot-vcfstats -P -p plots stats.vchk
```

For RoH, create a new working directory, place `input.vcf` and the `bcftools roh`
text result `roh.txt` there, then use the same commands on all three backends:

```sh
taf-bcftools cp /opt/bcftools/share/roh-viz/d3.v7.min.js .
taf-bcftools cp /opt/bcftools/share/roh-viz/pako.min.js .
taf-bcftools roh-viz -e 1 -c 1 -i roh.txt -v input.vcf -l 0 -o report.html
```

Open `report.html` directly in a browser. These local JS filenames are recognized
by the unmodified upstream embedding code; no server, port, CDN or container must
remain running once the embedded report exists. Use a fresh output directory to
avoid replacing unrelated JS files. Without `-e 1`, upstream links to online CDNs;
with `-e 1` but without the two local assets, upstream wget downloads them. Thus
the documented local-copy procedure is necessary for offline generation.
Upstream `roh-viz -o` replaces an existing output file; it has no separate force
confirmation. Choose a new report path when you need to preserve an earlier run.

### TAFFISH help

```sh
taf-bcftools-v1.25-r1 --help
```

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/bcftools/1.25-r1/) for the original help and, where available, structured guides, parameters and command previews.

## Inputs and Outputs

BCFtools reads and writes VCF and BCF. Reference-dependent operations also need the matching FASTA and its index. Other outputs include CSI or TBI indexes, text statistics and PNG plots.

## Technical Details

Release: [v1.25-r1](https://github.com/taffish/bcftools/tree/v1.25-r1) · [Package manifest](https://github.com/taffish/bcftools/blob/c9693fc3f170a4b01e4160997cd8038f1e1e2de3/taffish.toml) · Image: `ghcr.io/taffish/bcftools:1.25-r1`

<details>
<summary>Package overview</summary>

`taf-bcftools` packages [BCFtools](https://samtools.github.io/bcftools/) and matching HTSlib for TAFFISH.

- Package/command: `bcftools` / `taf-bcftools`, kind `tool`, version `1.25-r1`.
- Image: `ghcr.io/taffish/bcftools:1.25-r1`; native `linux/amd64` and `linux/arm64`.
- Runtime: `bcftools 1.25`, `Using htslib 1.25`.
- Packaging license: Apache-2.0; GSL-enabled upstream binary: applicable GPL terms.

</details>

<details>
<summary>What This App Packages</summary>

Official [BCFtools 1.25](https://github.com/samtools/bcftools/releases/tag/1.25) and
[HTSlib 1.25](https://github.com/samtools/htslib/releases/tag/1.25) source releases are
compiled without algorithm patches. All installed BCFtools plugins, GSL support
(`cnv`, `polysomy`), HTSlib companions and upstream installed scripts are retained.

| Fixed input | SHA256 |
| --- | --- |
| BCFtools official tarball | `f96e583d2315998645bb56756f1c8f230c489512db2655b0f623198ebc8a2d99` |
| HTSlib official tarball | `158c271e4e2986bb2dd11283b640edc10c56695b293df77a109ce99480303730` |
| Debian 12 slim multi-platform base | `99c0b25c46d0214d5a2091092e7908907dcaecd6a962cde0ac700acee222b6f3` |

The Dockerfile also fixes and checks D3 7.9.0/Pako 2.0.4 browser assets and their
licenses. Debian repositories and indirect Python dependencies are not a snapshot;
later rebuilding can resolve different revisions or fail if a source disappears.
These limitations are documented beside the affected Dockerfile instructions.
Checksums are never bypassed, and a later source failure does not authorize an
unannounced upstream substitution.

</details>

<details>
<summary>Scope and Contents</summary>

Supported capabilities include VCF/BCF viewing, conversion, filtering, calling,
normalization, annotation, merging, indexing, statistics, consensus, CNV/RoH and
plugins. Companion programs include `bgzip`, `tabix`, `htsfile`, `annot-tsv`,
`ref-cache`, `plot-vcfstats`, `plot-roh.py`, `roh-viz`, `run-roh.pl`, `color-chrs.pl`,
`gff2gff`, `gff2gff.py`, `guess-ploidy.py`, `vcfutils.pl` and `vrfs-variances`.
Python 3 with gffutils 0.13, NumPy 1.26.4 and Matplotlib 3.8.4, Perl, Bash,
gzip/gunzip and wget support these scripts.

No production reference genomes, annotation databases or learned models are
bundled. There is no GPU, MPI, desktop GUI or managed browser service. `roh-viz`
is an upstream static HTML generator, not a TAFFISH-authored analysis report.
The final `plot-vcfstats` summary PDF needs an external TeX toolchain; this image
supports `-P` plots and intentionally does not bundle pdflatex/tectonic.

</details>

<details>
<summary>Backends</summary>

Select one backend with `TAFFISH_CONTAINER_BACKEND=docker`, `podman` or
`apptainer`. Ordinary CLI/plot commands are otherwise identical. Apptainer needs
Linux. For an explicit shared reference outside the normal working-directory bind:

```sh
TAFFISH_CONTAINER_BACKEND=docker TAFFISH_DOCKER_RUN_ARGS='--volume /srv/refs:/refs:ro' taf-bcftools bcftools norm -f /refs/ref.fa input.vcf.gz -Oz -o norm.vcf.gz
TAFFISH_CONTAINER_BACKEND=podman TAFFISH_PODMAN_RUN_ARGS='--volume /srv/refs:/refs:ro' taf-bcftools bcftools norm -f /refs/ref.fa input.vcf.gz -Oz -o norm.vcf.gz
TAFFISH_CONTAINER_BACKEND=apptainer TAFFISH_APPTAINER_RUN_ARGS='--bind /srv/refs:/refs:ro' taf-bcftools bcftools norm -f /refs/ref.fa input.vcf.gz -Oz -o norm.vcf.gz
```

Read-only mounts do not grant host permissions. For paths containing spaces,
preserve quotes inside the RUN_ARGS value as well. Backend-specific site security
and administrator setup remain outside this app; no sudo or daemon installation
is required for normal CLI analysis.

</details>

<details>
<summary>Verification and Troubleshooting</summary>

Local candidate validation on 2026-10-28/29 used native builds of both declared
platforms and the actual generated wrapper. It is not evidence of publication or
of a completed public GitHub Actions/Index run.

| Native host / backend | Independent offline manifest tests | Real wrapper |
| --- | --- | --- |
| xjp Linux amd64 / Docker | Normal, read-only rootfs, non-root with no capabilities: PASS | PASS |
| xjp Linux amd64 / Podman | Normal, read-only rootfs, non-root with no capabilities: PASS | PASS |
| xjp Linux amd64 / Apptainer | Actual read-only SIF, clean/contained, offline: PASS | PASS |
| Local ARM64 / Docker | Normal, read-only rootfs, non-root with no capabilities: PASS | PASS |
| Local ARM64 / Podman | Normal, read-only rootfs, non-root with no capabilities: PASS | PASS |
| ARM64 Linux / Apptainer | Not separately validated | Not separately validated |

The manifest checks cover exact versions and exit codes, interfaces, plugins,
indexed VCF reads, 1.25 options, native PNG and embedded HTML generation. Wrapper
checks additionally cover arguments/paths with spaces, missing inputs, read-only
shared references and alias mounts, and a tiny alignment-to-pileup-to-call path.
The generated upstream HTML was opened directly as a local file and its charts,
selection controls, zoom and narrow-window display were confirmed by the maintainer.
Browser console/network diagnostics were not captured by automation; the embedded
artifact and runtime generation do not require external scripts or a server.

Docker image sizes are 408,985,742 bytes (amd64, about 409.0 MB) and 420,057,146
bytes (arm64, about 420.1 MB). Multi-stage compilation keeps sources, build tools,
headers and static libraries out of the final image; package caches and pip/setup
tooling are removed in their installation layer. Python plotting dependencies
remain because upstream helpers need them. These are local uncompressed image
sizes, not registry transfer sizes or a promise of permanent reproducibility.
Build-time probes are limited to exact identity, tiny plugin and indexing paths;
browser rendering and time-sensitive checks do not gate ARM64 compilation.

Reference-name/build mismatches require correcting the supplied inputs, not
changing algorithms. Permission failures require a readable prepared reference
and writable output/scratch. Missing local JS is fixed by the two explicit copies
above. Optional TeX PDF, production-scale analysis, remote object stores, external
ref-cache services and production reference installation are not certified by
the synthetic packaging tests.

</details>

## License and Citation

TAFFISH packaging: `Apache-2.0`.

Upstream license information: MIT/Expat or GPL.

### Inputs, Outputs and Shared References

Inputs are VCF/BCF plus subcommand-specific FASTA, FASTA index, alignments, region,
sample or annotation files. Match the reference build and contig names yourself.
Outputs include VCF/BCF, CSI/TBI indexes, text statistics, consensus, plots and HTML.
They go to stdout or the requested writable path; no output is intended for `/opt`.
Matplotlib may use a temporary cache; set `MPLCONFIGDIR` to a writable directory
when running under a restrictive policy. Image contents remain read-only compatible.

Resources are classified at file/content identity level:

- Supplied FASTA plus index, GFF and annotation files are explicit project inputs.
  Record their source/version/checksum and license. No species/build is selected
  or downloaded automatically. A missing local reference is an error.
- D3/Pako are small, versioned, checksummed, redistributable bundled software,
  not per-user downloaded models or a reference catalog.
- HTSlib `ref-cache` is an optional upstream HTTP reference proxy. Its resource
  unit is an M5/MD5-addressed raw uppercase sequence, not a BCFtools release bundle.
  Upstream verifies downloaded MD5, stages before rename and never evicts entries.
  It only fetches when explicitly started and requested; `-U` disables upstream
  access. This app preserves the executable, but does not install a system daemon,
  expose a network service or claim production reference-service lifecycle QA.
  A new TAFFISH catalog/downloader is not introduced: the main analysis interface
  consumes user-selected local files; sites operating the separate proxy should
  follow [HTSlib's ref-cache manual](https://www.htslib.org/doc/ref-cache.html).
  The scope of this release is CLI/local references and read-only sharing;
  managed reference-proxy operation is deferred to a separate app.

An administrator can prepare a versioned reference directory once, e.g.
`/usr/local/share/taffish/databases/bcftools/reference-build-id` or
`/opt/taffish/databases/bcftools/reference-build-id`; a personal equivalent is
`~/.local/share/taffish/databases/bcftools/reference-build-id`. Use traversable
directories (normally 0755), readable regular files (0644), and prebuild the FASTA
index before making the directory read-only. Record and verify hashes before
sharing. Users need not redownload it. Sharing depends on each reference's terms;
the software license is not a license for third-party reference data.

There is no automatic root discovery or fallback download. Choose an explicit
mount and `-f` path, preserving upstream scientific choices and avoiding hidden
resource replacement. `REF_PATH` can explicitly select a prepared MD5 store or
remote endpoint; do not use remote URLs for reproducible offline runs.

Packaging is Apache-2.0. BCFtools/HTSlib retain their original licenses under
`/opt/bcftools/share/licenses/`; this GSL-enabled BCFtools build is subject to GPL
terms. D3 (ISC) and Pako (MIT, including its upstream attribution) licenses are
in `/opt/bcftools/share/roh-viz/`. No upstream source is modified.

Cite Danecek et al., *Twelve years of SAMtools and BCFtools*, GigaScience (2021),
[DOI: 10.1093/gigascience/giab008](https://doi.org/10.1093/gigascience/giab008).

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.
