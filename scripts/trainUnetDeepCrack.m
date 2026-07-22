%trainUnetDeepCrack Train a full DeepCrack U-Net model.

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

[~, ~, modelInfo] = crack.trainUnet(cfg);
disp(modelInfo);
fprintf("Trained model saved to: %s\n", cfg.DeepLearning.ModelFile);
