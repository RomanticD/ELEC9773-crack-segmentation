%runClassicalCrack500Crops Evaluate the tuned method on CRACK500 test crops.

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(projectRoot, "src")));

cfg = crack.defaultConfig(projectRoot);
cfg.DatasetName = "CRACK500";
cfg.Evaluation.Split = "test";
cfg.Evaluation.DatasetVariant = "crops";
cfg.Evaluation.MaxImages = inf;
cfg.Evaluation.NumReviewFigures = 8;
[cfg, profile] = crack.applyClassicalProfile(cfg, "CRACK500", "crops");

[~, summaryTable, runInfo] = crack.runClassicalExperiment(cfg);

disp(summaryTable);
fprintf("CRACK500 crop output: %s\n", runInfo.OutputDir);
fprintf("Evaluated samples: %d\n", runInfo.NumSamples);
fprintf("Classical profile: %s\n", profile.Name);
fprintf("Mean F1: %.4f\n", summaryTable.Mean(summaryTable.Metric == "F1"));
fprintf("Mean IoU: %.4f\n", summaryTable.Mean(summaryTable.Metric == "IoU"));
