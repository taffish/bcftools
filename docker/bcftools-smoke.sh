#!/bin/sh
# Independent, offline probes. Each invocation owns only its mktemp directory.
set -eu
mode=${1:-identity}
if [ "$mode" = identity ]; then
    version=$(bcftools --version)
    printf '%s\n' "$version" | grep -Fx 'bcftools 1.25' >/dev/null
    printf '%s\n' "$version" | grep -Fx 'Using htslib 1.25' >/dev/null
    for tool in bgzip tabix htsfile; do
        version=$("$tool" --version)
        printf '%s\n' "$version" | grep -Fx "$tool (htslib) 1.25" >/dev/null
    done
    printf 'bcftools smoke identity: PASS\n'
    exit 0
fi
if [ "$mode" = interfaces ]; then
    python3 - <<'PY'
import subprocess
checks = [
    (["bcftools", "--help"], "Program: bcftools", {0}),
    (["bcftools", "polysomy", "-h"], "bcftools polysomy", {1}),
    (["bcftools", "cnv", "-h"], "bcftools cnv", {1}),
    (["bcftools", "norm", "-h"], "--no-realign", {1}),
    (["bcftools", "csq", "-h"], "--format", {255}),
    (["annot-tsv", "--help"], "Version: 1.25", {0}),
    (["ref-cache"], "ref-cache [options]", {1}),
    (["roh-viz", "-h"], "HTML/JavaScript visualization", {255}),
    (["run-roh.pl", "-h"], "convenience wrapper", {255}),
]
for command, marker, codes in checks:
    r = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    assert r.returncode in codes and marker in r.stdout, (command, r.returncode, r.stdout)
PY
    printf 'bcftools smoke interfaces: PASS\n'
    exit 0
fi
case "$mode" in plugin|index|release|plot|html) ;; *) echo "Unknown smoke mode: $mode" >&2; exit 2;; esac
work=$(mktemp -d /tmp/bcftools-smoke.XXXXXXXX)
trap 'rm -rf -- "$work"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
cd "$work"
printf '##fileformat=VCFv4.2\n##contig=<ID=chr1,length=500000>\n##FORMAT=<ID=GT,Number=1,Type=String,Description=Genotype>\n#CHROM\tPOS\tID\tREF\tALT\tQUAL\tFILTER\tINFO\tFORMAT\tS1\nchr1\t100\t.\tA\tG\t50\tPASS\t.\tGT\t0/1\nchr1\t200000\t.\tC\tT\t10\tPASS\t.\tGT\t1/1\n' > in.vcf
case "$mode" in
    plugin)
        bcftools +fill-tags in.vcf -Ob -o tagged.bcf -- -t AC,AN
        bcftools query -f '%INFO/AC\t%INFO/AN\n' tagged.bcf > tags.tsv
        printf '1\t2\n2\t2\n' > expected.tsv
        cmp tags.tsv expected.tsv
        plugins=$(bcftools plugin -l)
        printf '%s\n' "$plugins" | grep -Fx trio-dnm3 >/dev/null
        if printf '%s\n' "$plugins" | grep -Fx trio-dnm2 >/dev/null; then exit 1; fi
        ;;
    index)
        bgzip -c in.vcf > in.vcf.gz
        tabix -p vcf in.vcf.gz
        bcftools view -H -r chr1:1-1000 in.vcf.gz > region.vcf
        test "$(wc -l < region.vcf)" -eq 1
        test -s in.vcf.gz.tbi
        htsfile in.vcf.gz > format.txt
        grep -F VCF format.txt >/dev/null
        ;;
    release)
        bcftools view --progress=10 -i 'QUAL>=30' -Ov -o filtered.vcf in.vcf
        bcftools query -f '%POS\n' filtered.vcf > positions.txt
        test "$(cat positions.txt)" = 100
        bcftools sort --threads 1 -Ov -o sorted.vcf in.vcf
        bcftools +fill-tags sorted.vcf -Ov -o tags.vcf -- -t AC,AN
        bcftools norm --no-realign -m -any -Ov -o normalized.vcf tags.vcf
        bcftools query -f '%INFO/AC\t%INFO/AN\n' normalized.vcf > tags.tsv
        printf '1\t2\n2\t2\n' > expected.tsv
        cmp tags.tsv expected.tsv
        ;;
    plot)
        export MPLCONFIGDIR="$work/mpl" MPLBACKEND=Agg
        bcftools stats in.vcf > stats.vchk
        plot-vcfstats -P -p plots stats.vchk
        python3 -c 'from pathlib import Path; p=list(Path("plots").glob("*.png")); assert p; assert all(x.read_bytes().startswith(b"\x89PNG\r\n\x1a\n") for x in p)'
        ;;
    html)
        cp /opt/bcftools/share/roh-viz/d3.v7.min.js /opt/bcftools/share/roh-viz/pako.min.js .
        printf '# The command line was: bcftools roh\nRG\tS1\tchr1\t1\t250000\t249999\t2\t50\n' > roh.txt
        roh-viz -e 1 -c 1 -i roh.txt -v in.vcf -l 0 -o report.html
        test -s report.html
        grep -F '<!DOCTYPE html>' report.html >/dev/null
        if grep -E '<script[^>]*src=' report.html; then exit 1; fi
        ;;
esac
printf 'bcftools smoke %s: PASS\n' "$mode"
