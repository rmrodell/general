#!/usr/bin/env Rscript

# --- Load Libraries ---
suppressPackageStartupMessages({
    library(argparse)
    library(data.table)
    library(ggplot2)
})

# --- Argument Parsing ---
parser <- ArgumentParser(description = "Plot MAPQ score distribution.")
parser$add_argument("--infile", required = TRUE, help = "Input .txt file of MAPQ scores.")
parser$add_argument("--outfile", required = TRUE, help = "Output .png file for the plot.")
parser$add_argument("--title_prefix", required = TRUE, help = "Sample name for the plot title.")
args <- parser$parse_args()

# --- Read Data ---
mapq_data <- fread(args$infile, col.names = "MAPQ")

# --- Plotting ---
if (nrow(mapq_data) > 0) {
    p <- ggplot(mapq_data, aes(x = MAPQ)) +
      geom_histogram(binwidth = 1, fill = "steelblue", color = "black", na.rm = TRUE) +
      labs(
        title = paste("MAPQ Score Distribution for", args$title_prefix),
        x = "Mapping Quality (MAPQ)",
        y = "Number of Alignments (Frequency)"
      ) +
      scale_x_continuous(breaks = seq(0, 70, by = 10), limits = c(-1, 70)) +
      theme_bw(base_size = 14)

    # Save the plot
    ggsave(args$outfile, plot = p, width = 8, height = 6, dpi = 300)
    cat(paste("  -> Plot saved to:", args$outfile, "\n"))
} else {
    cat(paste("  -> Input file", args$infile, "is empty. No plot generated.\n"))
}