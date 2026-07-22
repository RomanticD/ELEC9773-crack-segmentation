function split = splitDeepLearningSamples(cfg)
%splitDeepLearningSamples Return train/validation/test sample tables.

samples = crack.loadDataset(cfg.DeepLearning.DatasetName, cfg.RootFolder);

trainSamples = samples(samples.Split == "train", :);
validationSamples = samples(samples.Split == "val", :);
testSamples = samples(samples.Split == "test", :);

rng(cfg.RandomSeed, "twister");
order = randperm(height(trainSamples));
trainSamples = trainSamples(order, :);

if isempty(validationSamples)
    numValidation = min(cfg.DeepLearning.ValidationLimit, max(1, floor(0.2 * height(trainSamples))));
    validationSamples = trainSamples(1:numValidation, :);
    trainSamples = trainSamples(numValidation + 1:end, :);
end

if isfinite(cfg.DeepLearning.TrainingLimit)
    trainSamples = trainSamples(1:min(height(trainSamples), cfg.DeepLearning.TrainingLimit), :);
end
if isfinite(cfg.DeepLearning.ValidationLimit)
    validationSamples = validationSamples(1:min(height(validationSamples), cfg.DeepLearning.ValidationLimit), :);
end
if isfinite(cfg.DeepLearning.TestLimit)
    testSamples = testSamples(1:min(height(testSamples), cfg.DeepLearning.TestLimit), :);
end

split = struct();
split.Train = trainSamples;
split.Validation = validationSamples;
split.Test = testSamples;

end
