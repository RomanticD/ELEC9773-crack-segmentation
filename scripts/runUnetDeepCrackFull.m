%runUnetDeepCrackFull Evaluate the full DeepCrack U-Net on the full test split.

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(projectRoot, "src")));

cfg = crack.defaultConfig(projectRoot);
cfg.DeepLearning.DatasetName = "DeepCrack";
cfg.DeepLearning.TrainingLimit = inf;
cfg.DeepLearning.ValidationLimit = inf;
cfg.DeepLearning.TestLimit = inf;
cfg.DeepLearning.MaxEpochs = 10;
cfg.DeepLearning.MiniBatchSize = 8;
cfg.DeepLearning.ValidationFrequency = 30;
cfg.DeepLearning.ExecutionEnvironment = "auto";
cfg.DeepLearning.ModelFile = fullfile(cfg.ModelRoot, "unet_deepcrack_full.mat");
cfg.DeepLearning.CrackThreshold = 0.35;
cfg.Evaluation.NumReviewFigures = 8;

assert(isfile(cfg.DeepLearning.ModelFile), "crack:ModelNotFound", ...
    "Full DeepCrack U-Net model not found. Run scripts/trainUnetDeepCrack.m first: %s", ...
    cfg.DeepLearning.ModelFile);

[~, summaryTable, runInfo] = crack.runDeepLearningExperiment( ...
    cfg.DeepLearning.ModelFile, cfg);

disp(summaryTable);
fprintf("Full DeepCrack U-Net output: %s\n", runInfo.OutputDir);
fprintf("Evaluated samples: %d\n", runInfo.NumSamples);
fprintf("Crack threshold: %.2f\n", runInfo.CrackThreshold);
fprintf("Mean F1: %.4f\n", summaryTable.Mean(summaryTable.Metric == "F1"));
fprintf("Mean IoU: %.4f\n", summaryTable.Mean(summaryTable.Metric == "IoU"));
