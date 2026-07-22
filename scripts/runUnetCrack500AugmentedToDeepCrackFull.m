%runUnetCrack500AugmentedToDeepCrackFull Test augmented CRACK500 U-Net on DeepCrack.

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(projectRoot, "src")));

cfg = crack.defaultConfig(projectRoot);
cfg.DeepLearning.DatasetName = "CRACK500";
cfg.DeepLearning.TrainingLimit = inf;
cfg.DeepLearning.ValidationLimit = inf;
cfg.DeepLearning.TestLimit = inf;
cfg.DeepLearning.ExecutionEnvironment = "auto";
cfg.DeepLearning.ModelFile = fullfile(cfg.ModelRoot, "unet_crack500_augmented.mat");
cfg.DeepLearning.CrackThreshold = 0.35;
cfg.Evaluation.MaxImages = inf;
cfg.Evaluation.NumReviewFigures = 8;

assert(isfile(cfg.DeepLearning.ModelFile), "crack:ModelNotFound", ...
    "Augmented CRACK500 U-Net model not found. Run scripts/trainUnetCrack500Augmented.m first: %s", ...
    cfg.DeepLearning.ModelFile);

[~, summaryTable, runInfo] = crack.runDeepLearningTransferExperiment( ...
    cfg.DeepLearning.ModelFile, cfg, "DeepCrack", "test");

disp(summaryTable);
fprintf("Augmented CRACK500 to DeepCrack transfer output: %s\n", runInfo.OutputDir);
fprintf("Evaluated samples: %d\n", runInfo.NumSamples);
fprintf("Crack threshold: %.2f\n", runInfo.CrackThreshold);
fprintf("Mean F1: %.4f\n", summaryTable.Mean(summaryTable.Metric == "F1"));
fprintf("Mean IoU: %.4f\n", summaryTable.Mean(summaryTable.Metric == "IoU"));
