%trainUnetMedium Train and evaluate a medium DeepCrack U-Net baseline.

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

[~, ~, modelInfo] = crack.trainUnet(cfg);
[~, summaryTable, runInfo] = crack.runDeepLearningExperiment( ...
    cfg.DeepLearning.ModelFile, cfg);

disp(modelInfo);
disp(summaryTable);
fprintf("Medium model: %s\n", cfg.DeepLearning.ModelFile);
fprintf("Medium evaluation: %s\n", runInfo.OutputDir);
