%runClassicalCrack500Full Evaluate tuned classical segmentation on full CRACK500 test split.

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(projectRoot, "src")));

cfg = crack.defaultConfig(projectRoot);
cfg.DatasetName = "CRACK500";
cfg.Evaluation.Split = "test";
cfg.Evaluation.MaxImages = inf;
cfg.Evaluation.NumReviewFigures = 8;

% Parameters selected by quick validation search. Re-run tuning before final
% reporting if a wider search space is introduced.
cfg.Classical.SauvolaK = 0.15;
cfg.Classical.WindowSize = 101;
cfg.Classical.MinArea = 1500;

[~, summaryTable, runInfo] = crack.runClassicalExperiment(cfg);

disp(summaryTable);
fprintf("Full CRACK500 classical output: %s\n", runInfo.OutputDir);
fprintf("Evaluated samples: %d\n", runInfo.NumSamples);
fprintf("Mean F1: %.4f\n", summaryTable.Mean(summaryTable.Metric == "F1"));
fprintf("Mean IoU: %.4f\n", summaryTable.Mean(summaryTable.Metric == "IoU"));
