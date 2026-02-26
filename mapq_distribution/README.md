Extract MAPQ scores from all *_mapped.sam files in the subdirectory of a parent directory with samtools. 
Saves individual files for each sam file. 
Makes individual histogram for each sam file.

Aggregates MAPQ scores for everything in the parent directory.
Makes a single histogram with the MAPQ scores of the individual file overlaid.

```
bash $HOME/rodell/general/mapq_histograms/mapq_histograms.sh <parent_dir>
```