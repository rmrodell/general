#!/usr/bin/env Rscript

# --- Load Libraries ---
suppressPackageStartupMessages({
    library(argparse)
    library(data.table)
    library(ggplot2)
    #library(viridis) # For colorblind-friendly palettes
})

# --- Argument Parsing ---
parser <- ArgumentParser(description = "Plot aggregated MAPQ score distributions.")
parser$add_argument("--infile", required = TRUE, help = "Input .tsv file of aggregated MAPQ scores.")
parser$add_argument("--outfile", required = TRUE, help = "Output .png file for the aggregated plot.")
args <- parser$parse_args()

# --- Read Data ---
mapq_data <- fread(args$infile)

# --- Plotting ---
if (nrow(mapq_data) > 0) {
    p <- ggplot(mapq_data, aes(x = MAPQ, color = sample, fill = sample)) +
      # Use geom_density for a clear comparison of distributions
      geom_density(alpha = 0.2, linewidth = 1) +
      labs(
        title = "Aggregated Distribution of MAPQ Scores",
        x = "Mapping Quality (MAPQ)",
        y = "Density"
      ) +
      scale_x_continuous(breaks = seq(0, 70, by = 10), limits = c(-1, 70)) +
      # Use a colorblind-friendly palette
    #   scale_color_viridis_d() +
    #   scale_fill_viridis_d() +
      theme_bw(base_size = 14) +
      theme(legend.position = "bottom")

    # Save the plot
    ggsave(args$outfile, plot = p, width = 10, height = 7, dpi = 300)
    cat(paste("  -> Aggregated plot saved to:", args$outfile, "\n"))
} else {
    cat(paste("  -> Input file", args$infile, "is empty. No plot generated.\n"))
}