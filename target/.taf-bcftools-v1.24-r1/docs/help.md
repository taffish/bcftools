taf-bcftools 1.24-r1

Purpose:
  Run BCFtools 1.24 with HTSlib 1.24 for VCF/BCF manipulation,
  variant calling, filtering, normalization, annotation, indexing,
  statistics, plugins, and related helper scripts.

Usage:
  taf-bcftools -- --help
  taf-bcftools -- --version
  taf-bcftools bcftools SUBCOMMAND [ARGS...]
  taf-bcftools COMMAND [ARGS...]

Common workflows:
  taf-bcftools bcftools view input.vcf.gz
  taf-bcftools bcftools stats input.vcf.gz > input.vchk
  taf-bcftools bcftools norm -f ref.fa input.vcf.gz -Oz -o normalized.vcf.gz
  taf-bcftools bcftools filter -i 'QUAL>=30' input.vcf.gz -Oz -o filtered.vcf.gz
  taf-bcftools bcftools index filtered.vcf.gz
  taf-bcftools bcftools +fill-tags input.vcf.gz -Oz -o tagged.vcf.gz -- -t AC,AN,AF

Companion commands:
  taf-bcftools bgzip -c input.vcf > input.vcf.gz
  taf-bcftools tabix -p vcf input.vcf.gz
  taf-bcftools htsfile input.vcf.gz
  taf-bcftools plot-vcfstats -P -p stats-plots input.vchk
  taf-bcftools roh-viz --help

Packaged commands:
  bcftools                         Main BCFtools executable and plugins
  bgzip, tabix, htsfile            HTSlib compression, indexing, inspection
  annot-tsv, ref-cache             HTSlib annotation and reference caching
  plot-vcfstats, plot-roh.py       Statistics and RoH plotting helpers
  roh-viz, run-roh.pl              RoH visualization and batch helper
  gff2gff, gff2gff.py              GFF conversion helpers for bcftools csq
  guess-ploidy.py, vcfutils.pl     Ploidy plotting and VCF utilities
  color-chrs.pl, vrfs-variances    Additional installed upstream helpers

BCFtools 1.24:
  +trio-dnm2 was replaced by +trio-dnm3.
  csq adds --greedy; norm adds --no-realign[=NUM].
  Review upstream release notes for corrected filtering, merging,
  annotation, symbolic-allele, statistics, plugin, and CRAM behavior.

Inputs:
  VCF/VCF.GZ/BCF plus command-specific references, annotations,
  alignments, regions, samples, or indexes.

Key outputs:
  VCF/BCF streams and files, indexes, tables, statistics, consensus
  sequences, plots, and helper-generated HTML.
  Many commands write to stdout unless -o or shell redirection is used.

Command mode:
  BCFtools subcommands are not standalone executables.
  Use "taf-bcftools bcftools view ...", not "taf-bcftools view ...".
  A first non-option argument selects an executable in the image.

Platform and resources:
  Native image platforms: linux/amd64 and linux/arm64.
  Supported backends: Docker, Podman, and Apptainer.
  Input and output paths must be visible to the selected backend.
  No external database is bundled or required for basic VCF/BCF work.

Boundaries:
  Reference genomes and project-specific resources are user supplied.
  plot-vcfstats -P works without TeX; the final summary PDF needs
  pdflatex or tectonic in a separate environment.
  roh-viz --embed-d3 1 downloads D3/Pako with wget while generating
  an embedded report and therefore requires network access.
  Scientific parameter choices remain the user's responsibility.

Detailed documentation:
  https://github.com/taffish/bcftools
  https://samtools.github.io/bcftools/bcftools.html
  https://github.com/samtools/bcftools/releases/tag/1.24

Wrapper options:
  taf-bcftools --help       Show this TAFFISH help.
  taf-bcftools --version    Show TAFFISH package version.
  taf-bcftools --compile    Print generated shell code.
  taf-bcftools -- --help    Pass --help to the default bcftools command.

License:
  TAFFISH packaging: Apache-2.0.
  Upstream: MIT/Expat or GPL; this GSL-enabled build is distributed
  under the applicable GPL terms.
