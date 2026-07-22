function writeExperimentMarkdown(outputDir, cfg, samples, summaryTable)
%writeExperimentMarkdown Write a compact markdown run report.

reportPath = fullfile(outputDir, "README.md");
fid = fopen(reportPath, "w");
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, "# Classical Crack Segmentation Run\n\n");
fprintf(fid, "- Dataset: `%s`\n", cfg.DatasetName);
fprintf(fid, "- Method: `%s`\n", cfg.Classical.Method);
fprintf(fid, "- Samples: `%d`\n", height(samples));
fprintf(fid, "- Gaussian sigma: `%.3g`\n", cfg.Preprocess.GaussianSigma);
fprintf(fid, "- CLAHE tiles: `[%d %d]`\n", cfg.Preprocess.ClaheTiles(1), cfg.Preprocess.ClaheTiles(2));
fprintf(fid, "- Window size: `%d`\n", cfg.Classical.WindowSize);
fprintf(fid, "- Min area: `%d`\n", cfg.Classical.MinArea);
fprintf(fid, "- Scale normalisation: `%d`\n", cfg.Classical.ScaleNormalization);
fprintf(fid, "- Working size: `[%d %d]`\n", cfg.Classical.WorkingSize(1), cfg.Classical.WorkingSize(2));
fprintf(fid, "- Resize method: `%s`\n\n", cfg.Classical.ResizeMethod);

fprintf(fid, "## Summary Metrics\n\n");
fprintf(fid, "| Metric | Mean | Std | Median |\n");
fprintf(fid, "|---|---:|---:|---:|\n");
for i = 1:height(summaryTable)
    fprintf(fid, "| %s | %.6f | %.6f | %.6f |\n", summaryTable.Metric(i), ...
        summaryTable.Mean(i), summaryTable.Std(i), summaryTable.Median(i));
end

fprintf(fid, "\n## Artifacts\n\n");
fprintf(fid, "- `metrics.csv`: per-image metrics.\n");
fprintf(fid, "- `summary.csv`: aggregate metrics.\n");
fprintf(fid, "- `geometry_components.csv`: per-component crack length, width, orientation, and skeleton topology metrics.\n");
fprintf(fid, "- `predictions/`: binary masks and skeleton images when enabled.\n");
fprintf(fid, "- `figures/`: review panels for the first configured samples.\n");

end
