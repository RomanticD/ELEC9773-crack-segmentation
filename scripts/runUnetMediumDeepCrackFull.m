%runUnetMediumDeepCrackFull Evaluate the medium U-Net on full DeepCrack test split.

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(projectRoot, "src")));

cfg = crack.defaultConfig(projectRoot);
cfg.DeepLearning.TrainingLimit = 80;
cfg.DeepLearning.ValidationLimit = 20;
cfg.DeepLearning.TestLimit = inf;
cfg.DeepLearning.MaxEpochs = 6;
cfg.DeepLearning.MiniBatchSize = 4;
cfg.DeepLearning.ExecutionEnvironment = "cpu";
cfg.DeepLearning.ModelFile = fullfile(cfg.ModelRoot, "unet_deepcrack_medium.mat");
cfg.DeepLearning.CrackThreshold = 0.30;
cfg.Evaluation.NumReviewFigures = 8;

assert(isfile(cfg.DeepLearning.ModelFile), "crack:ModelNotFound", ...
    "Medium U-Net model not found. Run scripts/trainUnetMedium.m first: %s", ...
    cfg.DeepLearning.ModelFile);

[~, summaryTable, runInfo] = crack.runDeepLearningExperiment( ...
    cfg.DeepLearning.ModelFile, cfg);

disp(summaryTable);
fprintf("Full DeepCrack U-Net output: %s\n", runInfo.OutputDir);
fprintf("Evaluated samples: %d\n", runInfo.NumSamples);
fprintf("Crack threshold: %.2f\n", runInfo.CrackThreshold);
fprintf("Mean F1: %.4f\n", summaryTable.Mean(summaryTable.Metric == "F1"));
fprintf("Mean IoU: %.4f\n", summaryTable.Mean(summaryTable.Metric == "IoU"));
