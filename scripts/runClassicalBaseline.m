%runClassicalBaseline Run the tuned classical crack segmentation baseline.

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(projectRoot, "src")));

cfg = crack.defaultConfig(projectRoot);
cfg.DatasetName = "CFD";
cfg.Evaluation.MaxImages = inf;
cfg.Evaluation.NumReviewFigures = 8;

[metricsTable, summaryTable, runInfo] = crack.runClassicalExperiment(cfg);

disp(summaryTable);
fprintf("Classical baseline output: %s\n", runInfo.OutputDir);
fprintf("Mean F1: %.4f\n", summaryTable.Mean(summaryTable.Metric == "F1"));
fprintf("Mean IoU: %.4f\n", summaryTable.Mean(summaryTable.Metric == "IoU"));
