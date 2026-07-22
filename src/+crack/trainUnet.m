function [net, info, modelInfo] = trainUnet(cfg)
%trainUnet Train a compact U-Net semantic segmentation model.

if nargin < 1 || isempty(cfg)
    cfg = crack.defaultConfig();
end

if exist("unet", "file") ~= 2 || exist("trainnet", "file") ~= 2
    error("crack:MissingDeepLearningToolbox", ...
        "U-Net training requires Computer Vision Toolbox and Deep Learning Toolbox.");
end

if ~isfolder(cfg.ModelRoot)
    mkdir(cfg.ModelRoot);
end

rng(cfg.RandomSeed, "twister");
split = crack.splitDeepLearningSamples(cfg);
augmentation = struct("Enabled", false);
if isfield(cfg.DeepLearning, "Augmentation")
    augmentation = cfg.DeepLearning.Augmentation;
end
useAugmentation = isfield(augmentation, "Enabled") && augmentation.Enabled;
dsTrain = crack.createUnetDatastore(split.Train, cfg, useAugmentation);
dsValidation = crack.createUnetDatastore(split.Validation, cfg);

net = unet(cfg.DeepLearning.ImageSize, numel(cfg.DeepLearning.ClassNames), ...
    EncoderDepth=cfg.DeepLearning.EncoderDepth, ...
    NumFirstEncoderFilters=cfg.DeepLearning.NumFirstEncoderFilters);

options = trainingOptions("adam", ...
    MaxEpochs=cfg.DeepLearning.MaxEpochs, ...
    MiniBatchSize=cfg.DeepLearning.MiniBatchSize, ...
    InitialLearnRate=cfg.DeepLearning.InitialLearnRate, ...
    Shuffle="every-epoch", ...
    ValidationData=dsValidation, ...
    ValidationFrequency=cfg.DeepLearning.ValidationFrequency, ...
    ExecutionEnvironment=cfg.DeepLearning.ExecutionEnvironment, ...
    Plots=cfg.DeepLearning.Plots, ...
    Verbose=false);

[net, info] = trainnet(dsTrain, net, "crossentropy", options);

modelInfo = struct();
modelInfo.DatasetName = cfg.DeepLearning.DatasetName;
modelInfo.ImageSize = cfg.DeepLearning.ImageSize;
modelInfo.ClassNames = cfg.DeepLearning.ClassNames;
modelInfo.TrainingSamples = height(split.Train);
modelInfo.ValidationSamples = height(split.Validation);
modelInfo.TestSamples = height(split.Test);
modelInfo.Augmentation = augmentation;
modelInfo.CreatedAt = datetime("now");

save(cfg.DeepLearning.ModelFile, "net", "info", "modelInfo", "cfg", "-v7.3");

end
