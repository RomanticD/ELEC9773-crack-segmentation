%runClassicalCrack500Full Evaluate the tuned classical method on CRACK500 full images.

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(projectRoot, "src")));

cfg = crack.defaultConfig(projectRoot);
cfg.DatasetName = "CRACK500";
cfg.Evaluation.Split = "test";
cfg.Evaluation.DatasetVariant = "full";
cfg.Evaluation.MaxImages = inf;
cfg.Evaluation.NumReviewFigures = 8;

% Parameters selected on all 50 original-resolution validation images.
cfg.Classical.SauvolaK = 0.05;
cfg.Classical.WindowSize = 51;
cfg.Classical.MinArea = 300;
cfg.Classical.CloseRadius = 4;

[~, summaryTable, runInfo] = crack.runClassicalExperiment(cfg);

disp(summaryTable);
fprintf("Full CRACK500 classical output: %s\n", runInfo.OutputDir);
fprintf("Evaluated samples: %d\n", runInfo.NumSamples);
fprintf("Dataset variant: %s\n", runInfo.DatasetVariant);
fprintf("Mean F1: %.4f\n", summaryTable.Mean(summaryTable.Metric == "F1"));
fprintf("Mean IoU: %.4f\n", summaryTable.Mean(summaryTable.Metric == "IoU"));
