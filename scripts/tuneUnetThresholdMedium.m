%tuneUnetThresholdMedium Tune and evaluate the medium U-Net crack threshold.

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(projectRoot, "src")));

cfg = crack.defaultConfig(projectRoot);
cfg.DeepLearning.TrainingLimit = 80;
cfg.DeepLearning.ValidationLimit = 20;
cfg.DeepLearning.TestLimit = 40;
cfg.DeepLearning.MaxEpochs = 6;
cfg.DeepLearning.MiniBatchSize = 4;
cfg.DeepLearning.ExecutionEnvironment = "cpu";
cfg.DeepLearning.ModelFile = fullfile(cfg.ModelRoot, "unet_deepcrack_medium.mat");

thresholds = 0.10:0.05:0.90;
[thresholdTable, bestRow] = crack.tuneDeepLearningThresholds( ...
    cfg.DeepLearning.ModelFile, cfg, thresholds);

outputDir = fullfile(cfg.OutputRoot, "deep_learning_thresholds");
if ~isfolder(outputDir)
    mkdir(outputDir);
end
timestamp = string(datetime("now", Format="yyyyMMdd_HHmmss"));
tablePath = fullfile(outputDir, "unet_medium_thresholds_" + timestamp + ".csv");
writetable(thresholdTable, tablePath);

cfg.DeepLearning.CrackThreshold = bestRow.Threshold;
[~, summaryTable, runInfo] = crack.runDeepLearningExperiment( ...
    cfg.DeepLearning.ModelFile, cfg);

disp(thresholdTable(1:min(8, height(thresholdTable)), :));
disp(summaryTable);
fprintf("Best validation threshold: %.2f\n", bestRow.Threshold);
fprintf("Threshold table: %s\n", tablePath);
fprintf("Thresholded test evaluation: %s\n", runInfo.OutputDir);
