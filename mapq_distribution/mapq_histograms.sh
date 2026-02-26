#!/bin/bash

ml biology samtools

# --- Argument Parsing ---
PARENT_DIR=$1
if [ -z "$PARENT_DIR" ]; then
    echo "Usage: $0 <parent_directory>"
    exit 1
fi
if [ ! -d "$PARENT_DIR" ]; then
    echo "Error: Directory not found at $PARENT_DIR"
    exit 1
fi

# --- Directory Setup ---
OUTPUT_DIR="${PARENT_DIR}/mapq_histograms"
mkdir -p "$OUTPUT_DIR"
echo "Output plots will be saved in: $OUTPUT_DIR"

# --- Main Loop ---
# Find all sam files and loop through them
for sam_file in $(find "$PARENT_DIR" -type f -name "*_mapped.sam"); do
    
    # Extract sample name from the filename
    sample_name=$(basename "$sam_file" _mapped.sam)
    echo "Processing sample: ${sample_name}"

    mapq_txt_file="${OUTPUT_DIR}/${sample_name}_mapq.txt"
    plot_file="${OUTPUT_DIR}/${sample_name}_mapq_histogram.png"

    # Extract the 5th column (MAPQ) from the SAM file
    samtools view -@ 4 "$sam_file" | cut -f 5 > "$mapq_txt_file"

    # Check if any scores were extracted before plotting
    if [ -s "$mapq_txt_file" ]; then
        # Call the R script to generate the plot
        Rscript /scratch/groups/nicolemm/rodell/SHAPE_InVitro/pipeline_comp/mapq_histograms/plot_mapq.R \
            --infile "$mapq_txt_file" \
            --outfile "$plot_file" \
            --title_prefix "$sample_name"
    else
        echo "  -> Warning: No alignments found in ${sam_file}. Skipping plot."
    fi
done

echo "--- All samples processed. ---"

# --- File Setup ---
AGGREGATED_FILE="${OUTPUT_DIR}/all_mapq_scores.tsv"
PLOT_FILE="${OUTPUT_DIR}/all_mapq_distribution.png"

# Prepare the aggregated file (remove old, add header)
rm -f "$AGGREGATED_FILE"
echo -e "sample\tMAPQ" > "$AGGREGATED_FILE"
echo "Aggregating MAPQ data into: $AGGREGATED_FILE"

# --- Main Loop to Aggregate Data ---
# Find all txt files containing "mapq" but not the aggregated file itself
for txt_file in $(find "$OUTPUT_DIR" -type f -name "*_mapq.txt"); do
    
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