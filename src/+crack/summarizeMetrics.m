function summary = summarizeMetrics(metricsTable)
%summarizeMetrics Compute mean and standard deviation for key metrics.

metricNames = ["Accuracy", "Precision", "Recall", "Specificity", ...
    "F1", "IoU", "FalsePositiveRate", "FalseNegativeRate", ...
    "PredictedCrackFraction", "TrueCrackFraction", "ElapsedSeconds", ...
    "FramesPerSecond", "CrackAreaPixels", "CrackDensity", ...
    "SkeletonLengthPixels", "SkeletonLengthPhysical", "BranchPointCount", ...
    "EndPointCount", "ComponentCount", "MeanCrackWidthPixels", ...
    "MeanCrackWidthPhysical", "TotalSegmentLengthPixels", ...
    "TotalSegmentLengthPhysical", "MeanSegmentLengthPixels", ...
    "MeanSegmentLengthPhysical", "DominantOrientationDegrees"];

means = zeros(numel(metricNames), 1);
stds = zeros(numel(metricNames), 1);
medians = zeros(numel(metricNames), 1);

for k = 1:numel(metricNames)
    if ~ismember(metricNames(k), string(metricsTable.Properties.VariableNames))
        values = NaN(height(metricsTable), 1);
    else
        values = metricsTable.(metricNames(k));
    end
    means(k) = mean(values, "omitmissing");
    stds(k) = std(values, "omitmissing");
    medians(k) = median(values, "omitmissing");
end

summary = table(metricNames', means, stds, medians, ...
    'VariableNames', ["Metric", "Mean", "Std", "Median"]);

end
