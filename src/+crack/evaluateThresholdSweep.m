function results = evaluateThresholdSweep(crackScore, groundTruthMask, thresholds, postprocessMinArea)
%evaluateThresholdSweep Evaluate one probability map at several thresholds.

if nargin < 3 || isempty(thresholds)
    thresholds = crack.evaluationThresholds(crackScore);
end
if nargin < 4 || isempty(postprocessMinArea)
    postprocessMinArea = 0;
end

numericClasses = {'double', 'single', 'uint8', 'uint16', 'uint32', 'uint64', ...
    'int8', 'int16', 'int32', 'int64'};
validateattributes(crackScore, numericClasses, ...
    {"2d", "real", "finite", "nonempty"}, mfilename, "crackScore");
validateattributes(thresholds, numericClasses, ...
    {"vector", "real", "finite", ">=", 0, "<=", 1, "nonempty"}, ...
    mfilename, "thresholds");
validateattributes(postprocessMinArea, numericClasses, ...
    {"scalar", "real", "finite", "integer", ">=", 0}, ...
    mfilename, "postprocessMinArea");
if ~(islogical(groundTruthMask) || isnumeric(groundTruthMask)) || ...
        isempty(groundTruthMask) || ~ismatrix(groundTruthMask)
    error("crack:evaluateThresholdSweep:InvalidGroundTruth", ...
        "groundTruthMask must be a nonempty two-dimensional logical or numeric array.");
end

thresholds = double(thresholds(:));
rowCount = numel(thresholds);
precision = zeros(rowCount, 1);
recall = zeros(rowCount, 1);
f1 = zeros(rowCount, 1);
iou = zeros(rowCount, 1);
predictedPixels = zeros(rowCount, 1);
for i = 1:rowCount
    predictedMask = crackScore >= thresholds(i);
    if postprocessMinArea > 0
        predictedMask = bwareaopen(predictedMask, postprocessMinArea);
    end
    metrics = crack.evaluateMask(predictedMask, groundTruthMask);
    precision(i) = metrics.Precision;
    recall(i) = metrics.Recall;
    f1(i) = metrics.F1;
    iou(i) = metrics.IoU;
    predictedPixels(i) = nnz(predictedMask);
end

ranking = f1;
ranking(isnan(ranking)) = -Inf;
[~, bestRow] = max(ranking);
if isempty(bestRow) || all(isinf(ranking) & ranking < 0)
    bestRow = 1;
end
isBest = false(rowCount, 1);
isBest(bestRow) = true;

results = table(thresholds, precision, recall, f1, iou, predictedPixels, isBest, ...
    'VariableNames', ["Threshold", "Precision", "Recall", "F1", "IoU", ...
    "PredictedPixels", "IsBest"]);
end
