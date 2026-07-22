function metrics = evaluateMask(predictedMask, groundTruthMask)
%evaluateMask Compute binary crack segmentation metrics.

predictedMask = logical(predictedMask);
groundTruthMask = logical(groundTruthMask);

if ~isequal(size(predictedMask), size(groundTruthMask))
    if exist("imresize", "file") == 2
        predictedMask = imresize(predictedMask, size(groundTruthMask), "nearest");
    else
        predictedMask = crack.internal.resizeNearest(predictedMask, size(groundTruthMask));
    end
    predictedMask = logical(predictedMask);
end

tp = nnz(predictedMask & groundTruthMask);
fp = nnz(predictedMask & ~groundTruthMask);
fn = nnz(~predictedMask & groundTruthMask);
tn = nnz(~predictedMask & ~groundTruthMask);
total = tp + fp + fn + tn;

metrics = struct();
metrics.TP = tp;
metrics.FP = fp;
metrics.FN = fn;
metrics.TN = tn;
metrics.Accuracy = safeDivide(tp + tn, total);
metrics.Precision = safeDivide(tp, tp + fp);
metrics.Recall = safeDivide(tp, tp + fn);
metrics.Sensitivity = metrics.Recall;
metrics.Specificity = safeDivide(tn, tn + fp);
metrics.F1 = safeDivide(2 * tp, 2 * tp + fp + fn);
metrics.Dice = metrics.F1;
metrics.IoU = safeDivide(tp, tp + fp + fn);
metrics.FalsePositiveRate = safeDivide(fp, fp + tn);
metrics.FalseNegativeRate = safeDivide(fn, fn + tp);
metrics.PredictedCrackFraction = safeDivide(nnz(predictedMask), total);
metrics.TrueCrackFraction = safeDivide(nnz(groundTruthMask), total);

end

function value = safeDivide(numerator, denominator)
if denominator == 0
    % Use the reporting convention that an undefined rate is zero. This is
    % especially useful for crack segmentation: an empty prediction should
    % report zero precision instead of leaking NaN into result tables.
    value = 0;
else
    value = double(numerator) ./ double(denominator);
end
end
