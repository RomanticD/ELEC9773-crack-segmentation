function [thresholdTable, bestRow] = tuneDeepLearningThresholds(modelPath, cfg, thresholds)
%tuneDeepLearningThresholds Select a crack probability threshold on validation data.

if nargin < 2 || isempty(cfg)
    cfg = crack.defaultConfig();
end
if nargin < 1 || isempty(modelPath)
    modelPath = cfg.DeepLearning.ModelFile;
end
if nargin < 3 || isempty(thresholds)
    thresholds = 0.10:0.05:0.90;
end

loaded = load(modelPath, "net", "modelInfo");
net = loaded.net;
if isfield(loaded, "modelInfo")
    cfg.DeepLearning.ImageSize = loaded.modelInfo.ImageSize;
    cfg.DeepLearning.ClassNames = loaded.modelInfo.ClassNames;
end

split = crack.splitDeepLearningSamples(cfg);
samples = split.Validation;
thresholds = thresholds(:);

metricCube = repmat(struct( ...
    "Precision", NaN, "Recall", NaN, "F1", NaN, "IoU", NaN, ...
    "PredictedCrackFraction", NaN), height(samples), numel(thresholds));

for i = 1:height(samples)
    I = imread(samples.ImagePath(i));
    truth = crack.readMask(samples.MaskPath(i));
    scoreResult = crack.predictDeepLearningScores(I, net, cfg);
    for t = 1:numel(thresholds)
        mask = scoreResult.CrackScore >= thresholds(t);
        if cfg.DeepLearning.PostprocessMinArea > 0
            mask = bwareaopen(mask, cfg.DeepLearning.PostprocessMinArea);
        end
        metrics = crack.evaluateMask(mask, truth);
        metricCube(i, t).Precision = metrics.Precision;
        metricCube(i, t).Recall = metrics.Recall;
        metricCube(i, t).F1 = metrics.F1;
        metricCube(i, t).IoU = metrics.IoU;
        metricCube(i, t).PredictedCrackFraction = metrics.PredictedCrackFraction;
    end
end

thresholdTable = table('Size', [numel(thresholds), 6], ...
    'VariableTypes', ["double", "double", "double", "double", "double", "double"], ...
    'VariableNames', ["Threshold", "Precision", "Recall", "F1", "IoU", ...
    "PredictedCrackFraction"]);

for t = 1:numel(thresholds)
    thresholdTable.Threshold(t) = thresholds(t);
    thresholdTable.Precision(t) = mean([metricCube(:, t).Precision], "omitmissing");
    thresholdTable.Recall(t) = mean([metricCube(:, t).Recall], "omitmissing");
    thresholdTable.F1(t) = mean([metricCube(:, t).F1], "omitmissing");
    thresholdTable.IoU(t) = mean([metricCube(:, t).IoU], "omitmissing");
    thresholdTable.PredictedCrackFraction(t) = mean([metricCube(:, t).PredictedCrackFraction], "omitmissing");
end

thresholdTable = sortrows(thresholdTable, "F1", "descend");
bestRow = thresholdTable(1, :);

end
