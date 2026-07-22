%runUnetCfdTiled Evaluate the augmented CRACK500 U-Net on full CFD with tiled inference.

cfg = crack.defaultConfig();
cfg.DeepLearning.DatasetName = "CRACK500";
cfg.DeepLearning.ModelFile = fullfile(cfg.ModelRoot, "unet_crack500_augmented.mat");
cfg.DeepLearning.CrackThreshold = 0.20;
cfg.DeepLearning.InferenceMode = "tiled";
cfg.DeepLearning.TileOverlapFraction = 0.50;
cfg.Evaluation.MaxImages = Inf;
cfg.Evaluation.NumReviewFigures = 6;

assert(isfile(cfg.DeepLearning.ModelFile), "crack:ModelNotFound", ...
    "Augmented CRACK500 U-Net model not found: %s", cfg.DeepLearning.ModelFile);

[metricsTable, summaryTable, runInfo] = crack.runDeepLearningTransferExperiment( ...
    cfg.DeepLearning.ModelFile, cfg, "CFD", "test");

disp(summaryTable);
fprintf("Full CFD tiled U-Net output: %s\n", runInfo.OutputDir);
fprintf("Evaluated samples: %d\n", runInfo.NumSamples);
fprintf("Inference mode: %s\n", cfg.DeepLearning.InferenceMode);
fprintf("Threshold: %.2f\n", cfg.DeepLearning.CrackThreshold);
