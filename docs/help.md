taf-bcftools 1.25-r1

Purpose:
  Manipulate VCF/BCF, call/filter variants, index files and create statistics
  and plots with BCFtools 1.25 and HTSlib 1.25.

Usage:
  taf-bcftools bcftools SUBCOMMAND [ARGS...]
  taf-bcftools COMMAND [ARGS...]
  taf-bcftools -- --help

Common tasks:
  taf-bcftools bcftools view input.vcf.gz
  taf-bcftools bcftools filter -i '"QUAL>=30"' input.vcf.gz -Oz -o filtered.vcf.gz
  taf-bcftools bcftools index filtered.vcf.gz
  taf-bcftools bcftools norm -f ref.fa input.vcf.gz -Oz -o normalized.vcf.gz
  taf-bcftools bcftools +fill-tags input.vcf.gz -Oz -o tagged.vcf.gz -- -t AC,AN,AF
  taf-bcftools bgzip -c input.vcf > input.vcf.gz
  taf-bcftools tabix -p vcf input.vcf.gz
  taf-bcftools bcftools stats input.vcf.gz > stats.vchk
  taf-bcftools plot-vcfstats -P -p plots stats.vchk

Required inputs:
  VCF/BCF; reference-dependent commands additionally need the matching FASTA
  and index. Alignments, annotation and sample files depend on the subcommand.
  No reference genome is downloaded by these local-file examples.

Key outputs:
  VCF/BCF, CSI/TBI indexes, text statistics, PNG plots and RoH HTML.
  Use -o or shell redirection; outputs remain in your mounted working directory.

Offline RoH HTML:
  In a new working directory, copy your VCF and bcftools roh output there.
  taf-bcftools cp /opt/bcftools/share/roh-viz/d3.v7.min.js .
  taf-bcftools cp /opt/bcftools/share/roh-viz/pako.min.js .
  taf-bcftools roh-viz -e 1 -c 1 -i roh.txt -v input.vcf -l 0 -o report.html
  Open report.html in a browser. No container port or running server is needed.
  Without -e 1, the upstream report needs online CDNs. Missing local JS makes
  upstream -e 1 download it; keep both supplied files in the working directory.

Shared references outside your working directory:
  An administrator may prepare a versioned directory once with readable FASTA
  and its index. Ordinary users mount it read-only and choose the reference.
  Docker:
    TAFFISH_CONTAINER_BACKEND=docker TAFFISH_DOCKER_RUN_ARGS='--volume /srv/refs:/refs:ro' taf-bcftools bcftools norm -f /refs/ref.fa input.vcf.gz -Oz -o norm.vcf.gz
  Podman:
    TAFFISH_CONTAINER_BACKEND=podman TAFFISH_PODMAN_RUN_ARGS='--volume /srv/refs:/refs:ro' taf-bcftools bcftools norm -f /refs/ref.fa input.vcf.gz -Oz -o norm.vcf.gz
  Apptainer:
    TAFFISH_CONTAINER_BACKEND=apptainer TAFFISH_APPTAINER_RUN_ARGS='--bind /srv/refs:/refs:ro' taf-bcftools bcftools norm -f /refs/ref.fa input.vcf.gz -Oz -o norm.vcf.gz

Immediate notes:
  The first non-option word selects an executable: use bcftools view, not view.
  Arguments are shell expressions: preserve inner quotes for spaces or shell
  operators, e.g. taf-bcftools bcftools view '"input with spaces.vcf"'.
  plot-vcfstats -P omits the final summary PDF; TeX is not included.
  Use explicit local references for offline work. REF_PATH URLs and ref-cache
  are opt-in upstream network facilities, not automatic TAFFISH installation.
  Native image platforms are amd64 and arm64. Apptainer requires Linux.

More help:
  taf-bcftools bcftools view --help
  taf-bcftools roh-viz --help
  https://github.com/taffish/bcftools
  https://samtools.github.io/bcftools/bcftools.html

Wrapper options:
  taf-bcftools --help       Show this installed-user help.
  taf-bcftools --version    Show TAFFISH package version.
  taf-bcftools --compile    Print generated shell code.
  taf-bcftools -- --version    Show upstream BCFtools and HTSlib versions.
