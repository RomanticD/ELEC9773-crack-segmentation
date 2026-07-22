%trainUnetCrack500Augmented Train a CRACK500 U-Net with robust augmentation.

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
cfg.DeepLearning.Augmentation.Enabled = true;

[~, ~, modelInfo] = crack.trainUnet(cfg);
disp(modelInfo);
fprintf("Augmented CRACK500 model saved to: %s\n", cfg.DeepLearning.ModelFile);
