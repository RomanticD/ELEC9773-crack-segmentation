function [tuningTable, bestRow] = tuneClassicalParameters(cfg, parameterGrid)
%tuneClassicalParameters Search classical segmentation parameters on a split.

if nargin < 1 || isempty(cfg)
    cfg = crack.defaultConfig();
end
if nargin < 2 || isempty(parameterGrid)
    parameterGrid = struct();
end
if ~isfield(parameterGrid, "Sensitivity")
    parameterGrid.Sensitivity = [0.10 0.15 0.20 0.25 0.30];
end
if ~isfield(parameterGrid, "WindowSize")
    parameterGrid.WindowSize = [25 35 51];
end
if ~isfield(parameterGrid, "MinArea")
    parameterGrid.MinArea = [60 120 250];
end
if ~isfield(parameterGrid, "CloseRadius")
    parameterGrid.CloseRadius = cfg.Classical.CloseRadius;
end
if ~isfield(parameterGrid, "MinMajorAxisLength")
    parameterGrid.MinMajorAxisLength = cfg.Classical.MinMajorAxisLength;
end

datasetVariant = "crops";
if isfield(cfg.Evaluation, "DatasetVariant")
    datasetVariant = string(cfg.Evaluation.DatasetVariant);
end
samples = crack.loadDataset(cfg.DatasetName, cfg.RootFolder, datasetVariant);
if isfield(cfg.Evaluation, "Split") && strlength(string(cfg.Evaluation.Split)) > 0
    samples = samples(samples.Split == string(cfg.Evaluation.Split), :);
end
if isfinite(cfg.Evaluation.MaxImages) && height(samples) > cfg.Evaluation.MaxImages
    rng(cfg.RandomSeed, "twister");
    selected = randperm(height(samples), cfg.Evaluation.MaxImages);
    samples = samples(selected, :);
end

numRuns = numel(parameterGrid.Sensitivity) * ...
    numel(parameterGrid.WindowSize) * numel(parameterGrid.MinArea) * ...
    numel(parameterGrid.MinMajorAxisLength) * ...
    numel(parameterGrid.CloseRadius);
tuningTable = table('Size', [numRuns 8], ...
    'VariableTypes', repmat("double", 1, 8), ...
    'VariableNames', ["Sensitivity", "WindowSize", "MinArea", ...
    "MinMajorAxisLength", "CloseRadius", "MeanF1", "MeanIoU", ...
    "MeanPredictedFraction"]);

rowIndex = 0;
for sensitivity = parameterGrid.Sensitivity
    for windowSize = parameterGrid.WindowSize
        for minArea = parameterGrid.MinArea
            for minMajorAxisLength = parameterGrid.MinMajorAxisLength
                for closeRadius = parameterGrid.CloseRadius
                    rowIndex = rowIndex + 1;
                    localCfg = cfg;
                    localCfg.Classical.SauvolaK = sensitivity;
                    localCfg.Classical.WindowSize = windowSize;
                    localCfg.Classical.MinArea = minArea;
                    localCfg.Classical.MinMajorAxisLength = minMajorAxisLength;
                    localCfg.Classical.CloseRadius = closeRadius;

                    f1 = zeros(height(samples), 1);
                    iou = zeros(height(samples), 1);
                    predictedFraction = zeros(height(samples), 1);

                    for i = 1:height(samples)
                        I = imread(samples.ImagePath(i));
                        truth = crack.readMask(samples.MaskPath(i));
                        result = crack.segmentClassical(I, localCfg);
                        metrics = crack.evaluateMask(result.Mask, truth);
                        f1(i) = metrics.F1;
                        iou(i) = metrics.IoU;
                        predictedFraction(i) = metrics.PredictedCrackFraction;
                    end

                    tuningTable(rowIndex, :) = {sensitivity, windowSize, ...
                        minArea, minMajorAxisLength, closeRadius, ...
                        mean(f1, "omitmissing"), mean(iou, "omitmissing"), ...
                        mean(predictedFraction, "omitmissing")};
                end
            end
        end
    end
end

tuningTable = sortrows(tuningTable, "MeanF1", "descend");
bestRow = tuningTable(1, :);

end
