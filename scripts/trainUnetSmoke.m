%trainUnetSmoke Train a tiny U-Net run to validate the deep learning path.

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(projectRoot, "src")));

cfg = crack.defaultConfig(projectRoot);
cfg.DeepLearning.ImageSize = [64 64 3];
cfg.DeepLearning.EncoderDepth = 2;
cfg.DeepLearning.NumFirstEncoderFilters = 8;
cfg.DeepLearning.MaxEpochs = 1;
cfg.DeepLearning.MiniBatchSize = 2;
cfg.DeepLearning.TrainingLimit = 4;
cfg.DeepLearning.ValidationLimit = 2;
cfg.DeepLearning.TestLimit = 2;
cfg.DeepLearning.ValidationFrequency = 2;
cfg.DeepLearning.ExecutionEnvironment = "cpu";
cfg.DeepLearning.ModelFile = fullfile(cfg.ModelRoot, "unet_smoke.mat");

[~, ~, modelInfo] = crack.trainUnet(cfg);
[~, summaryTable, runInfo] = crack.runDeepLearningExperiment(cfg.DeepLearning.ModelFile, cfg);

disp(modelInfo);
disp(summaryTable);
fprintf("Smoke model: %s\n", cfg.DeepLearning.ModelFile);
fprintf("Smoke evaluation: %s\n", runInfo.OutputDir);
