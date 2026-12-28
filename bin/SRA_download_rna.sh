# usage: SRA_download_rna.sh <SRR IDs>
# e.g. SRA_download_rna.sh SRR6794060 SRR6794061 SRR6794062
SRR_LIST="$@"

for srr in $SRR_LIST; do
    echo "Downloading and splitting $srr..."
    fasterq-dump --split-files $srr &
done

echo "All downloads started in background. Waiting for them to complete..."
wait

echo "All background downloads complete."


# Step 2: Compress the generated .fastq files using pigz
# This finds all .fastq files and compresses them in parallel.
find . -maxdepth 1 -name "*.fastq" -print0 | xargs -0 pigz

echo "Compression complete."
