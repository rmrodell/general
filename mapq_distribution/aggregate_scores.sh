#!/bin/bash

# --- Argument Parsing ---
INPUT_DIR=$1
if [ -z "$INPUT_DIR" ]; then
    echo "Usage: $0 <directory_containing_mapq_txt_files>"
    exit 1
fi
if [ ! -d "$INPUT_DIR" ]; then
    echo "Error: Directory not found at $INPUT_DIR"
    exit 1
fi

# --- File Setup ---
AGGREGATED_FILE="${INPUT_DIR}/all_mapq_scores.tsv"
PLOT_FILE="${INPUT_DIR}/all_mapq_distribution.png"

# Prepare the aggregated file (remove old, add header)
rm -f "$AGGREGATED_FILE"
echo -e "sample\tMAPQ" > "$AGGREGATED_FILE"
echo "Aggregating MAPQ data into: $AGGREGATED_FILE"

# --- Main Loop to Aggregate Data ---
# Find all txt files containing "mapq" but not the aggregated file itself
for txt_file in $(find "$INPUT_DIR" -type f -name "*_mapq.txt"); do
    
    # Extract sample name from the filename
    sample_name=$(basename "$txt_file" _mapq.txt)
    echo "Aggregating sample: ${sample_name}"

    # Use awk to prepend the sample name to each MAPQ score
    awk -v s="$sample_name" '{print s"\t"$0}' "$txt_file" >> "$AGGREGATED_FILE"

done

# --- Call R Script for Plotting ---
echo "All samples aggregated. Generating combined plot..."
Rscript /scratch/groups/nicolemm/rodell/SHAPE_InVitro/pipeline_comp/mapq_histograms/plot_aggregated.R \
    --infile "$AGGREGATED_FILE" \
    --outfile "$PLOT_FILE"

echo "--- Aggregated plot saved to: $PLOT_FILE ---"