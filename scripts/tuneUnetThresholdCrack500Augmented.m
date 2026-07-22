%tuneUnetThresholdCrack500Augmented Tune threshold for augmented CRACK500 U-Net.

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(projectRoot, "src")));

cfg = crack.defaultConfig(projectRoot);
cfg.DeepLearning.DatasetName = "CRACK500";
cfg.DeepLearning.TrainingLimit = inf;
cfg.DeepLearning.ValidationLimit = inf;
cfg.DeepLearning.TestLimit = inf;
cfg.DeepLearning.MaxEpochs = 8;
cfg.DeepLearning.MiniBatchSize = 8;
cfg.DeepLearning.ValidationFrequency = 120;
cfg.DeepLearning.ExecutionEnvironment = "auto";
cfg.DeepLearning.ModelFile = fullfile(cfg.ModelRoot, "unet_crack500_augmented.mat");
cfg.Evaluation.NumReviewFigures = 8;

assert(isfile(cfg.DeepLearning.ModelFile), "crack:ModelNotFound", ...
    "Augmented CRACK500 U-Net model not found. Run scripts/trainUnetCrack500Augmented.m first: %s", ...
    cfg.DeepLearning.ModelFile);

thresholds = 0.10:0.05:0.90;
[thresholdTable, bestRow] = crack.tuneDeepLearningThresholds( ...
    cfg.DeepLearning.ModelFile, cfg, thresholds);

outputDir = fullfile(cfg.OutputRoot, "deep_learning_thresholds");
if ~isfolder(outputDir)
    mkdir(outputDir);
end

timestamp = string(datetime("now", Format="yyyyMMdd_HHmmss"));
tablePath = fullfile(outputDir, "unet_crack500_augmented_thresholds_" + timestamp + ".csv");
writetable(thresholdTable, tablePath);

cfg.DeepLearning.CrackThreshold = bestRow.Threshold;
[~, summaryTable, runInfo] = crack.runDeepLearningExperiment( ...
    cfg.DeepLearning.ModelFile, cfg);

disp(thresholdTable(1:min(8, height(thresholdTable)), :));
disp(summaryTable);
fprintf("Best validation threshold: %.2f\n", bestRow.Threshold);
fprintf("Threshold table: %s\n", tablePath);
fprintf("Full augmented CRACK500 U-Net evaluation: %s\n", runInfo.OutputDir);
