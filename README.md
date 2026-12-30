# FeatureFlow

Genome annotation pipeline in Nextflow. Runs repeat masking, structural annotation and functional annotation on a genome assembly (get your genome assembly [here](https://github.com/artorias111/simple-asm)).

- Repeat masking and TE annotation with EarlGrey.
- Gene and ncRNA prediction with BRAKER4. RNA-seq is optional.
- Functional annotation with InterProScan.

Used by 4 researchers in two labs. Takes about 4 days per genome, used to take up to 2 weeks.

## Workflow

```mermaid
flowchart TB
    asm[/genome assembly/] --> mask["<b>Repeat masking</b><br/>EarlGrey"]
    mask -- masked genome --> genes["<b>Structural annotation</b><br/>BRAKER4"]
    rna[/"RNA-seq (optional)"/] -.-> genes
    prot[/protein reference/] --> genes
    genes -- proteins --> func["<b>Functional annotation</b><br/>InterProScan"]
    func --> merge["<b>Merge</b><br/>AGAT"]
    genes -- gene models --> merge
    merge --> out[/annotated GFF3/]
```

## Quick start

1. Copy the params template.

```bash
cp params_template.yaml params.yaml
```

2. Fill in `params.yaml`. Leave the rest as `null` if you don't have them.

```yaml
species_id: "my_fish"
genome_assembly: "/path/to/genome.fasta"
rna_reads: "/path/to/rnaseq_dir"        # optional, directory with R1/R2 fastq files
busco_lineage: "actinopterygii_odb12"
nthreads: 16
```

3. Run

```bash
nextflow run artorias111/FeatureFlow -params-file params.yaml
```

`nextflow.config` holds hardcoded paths to the tools and databases on our lab's cluster. To run elsewhere, point these paths to your own installs. The default `protein_ref` is for fish.

## Run modes

The pipeline picks what to run based on the inputs. There are no mode flags.

| Input | Runs |
|---|---|
| `genome_assembly` | full pipeline, protein-only evidence |
| + `rna_reads` or `bam` | full pipeline, RNA-seq and protein evidence |
| + `masked_genome` | skips repeat masking |
| `gene_annotation_gff` + `transcript_aa_fasta` | functional annotation only, no genome needed |

BAM files must be coordinate-sorted. For multiple BAMs, use a glob: `bam: "/path/to/rnaseq/*.bam"`.

## Outputs

Results are in `results/`.

| Directory | Contents |
|---|---|
| `merged_gene_annotations/` | final GFF3, with InterPro descriptions added |
| `EarlGrey/` | masked genome, transposable element annotations |
| `Braker4/` | gene models (GFF3), protein sequences, BUSCO completeness |
| `InterPro/` | protein domains (GFF3 and TSV) |
| `agat/` | gene models with functional annotations, summary report |

## Tools

| Tool | Version | Does |
|---|---|---|
| [EarlGrey](https://github.com/TobyBaril/EarlGrey) | 6.3.2 | transposable element annotation and masking |
| [BRAKER4](https://github.com/Gaius-Augustus/BRAKER4) | 0.5.0-beta | gene prediction |
| [InterProScan](https://github.com/ebi-pf-team/interproscan) | 5.70-102.0 | protein domains |
| [AGAT](https://github.com/NBISweden/AGAT) | | GFF parsing and merging |

## License

MIT, see `LICENSE`.
