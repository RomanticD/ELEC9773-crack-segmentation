%runClassicalDeepCrackFull Evaluate classical segmentation on full DeepCrack test split.

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(projectRoot, "src")));

cfg = crack.defaultConfig(projectRoot);
cfg.DatasetName = "DeepCrack";
cfg.Evaluation.Split = "test";
cfg.Evaluation.MaxImages = inf;
cfg.Evaluation.NumReviewFigures = 8;

[~, summaryTable, runInfo] = crack.runClassicalExperiment(cfg);

disp(summaryTable);
fprintf("Full DeepCrack classical output: %s\n", runInfo.OutputDir);
fprintf("Evaluated samples: %d\n", runInfo.NumSamples);
fprintf("Mean F1: %.4f\n", summaryTable.Mean(summaryTable.Metric == "F1"));
fprintf("Mean IoU: %.4f\n", summaryTable.Mean(summaryTable.Metric == "IoU"));
