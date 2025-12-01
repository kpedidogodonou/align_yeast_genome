#!/usr/bin/env bash

LOGFILE="align_yeast.log"
CPU=16
REF_FOLDER="yeast_genome"

log() {
    local level="$1"
    local timestamp
    timestamp="$(date '+%Y-%m-%d %H:%M:%S')"
    shift
    local msg="[$timestamp] [$level] $*"
    echo "$msg" | tee -a "$LOGFILE"
}

log INFO "Downloading Yeast reference genome..."
datasets download genome accession GCF_000146045.2

log INFO "Unziping..."
unzip -o ncbi_dataset.zip -d $REF_FOLDER


log INFO "Cleanning..."
rm ncbi_dataset.zip
mv $REF_FOLDER/ncbi_dataset/data $REF_FOLDER
rm -rf $REF_FOLDER/ncbi_dataset
mv $REF_FOLDER/data/GCF_000146045.2/GCF_000146045.2_R64_genomic.fna $REF_FOLDER/data/
rmdir $REF_FOLDER/data/GCF_000146045.2/

log INFO "Moving in  yeast_ref/data..."
cd $REF_FOLDER/data || exit

log INFO "Downloading reads..."
fasterq-dump SRR36206014

log INFO "Indexing reference genome..."
bwa index GCF_000146045.2_R64_genomic.fna

log INFO "Aligning reads to reference genome..."
bwa mem GCF_000146045.2_R64_genomic.fna SRR36206014_1.fastq SRR36206014_2.fastq >SRR36206014.sam  -t $CPU

log INFO "Aligning completed!"
