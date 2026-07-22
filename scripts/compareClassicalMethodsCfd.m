%compareClassicalMethodsCfd Compare classical segmentation methods on full CFD.

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(projectRoot, "src")));

methods = ["sauvola", "canny", "otsu"];
summaryRows = cell(numel(methods), 1);
runFolders = strings(numel(methods), 1);

for i = 1:numel(methods)
    cfg = crack.defaultConfig(projectRoot);
    cfg.DatasetName = "CFD";
    cfg.Evaluation.MaxImages = inf;
    cfg.Evaluation.NumReviewFigures = 3;
    cfg.Classical.Method = methods(i);

    [~, summaryTable, runInfo] = crack.runClassicalExperiment(cfg);
    runFolders(i) = string(runInfo.OutputDir);

    row = table(methods(i), runInfo.NumSamples, ...
        metricMean(summaryTable, "Precision"), ...
        metricMean(summaryTable, "Recall"), ...
        metricMean(summaryTable, "F1"), ...
        metricMean(summaryTable, "IoU"), ...
        metricMean(summaryTable, "FramesPerSecond"), ...
        string(runInfo.OutputDir), ...
        'VariableNames', ["Method", "Samples", "Precision", "Recall", ...
        "F1", "IoU", "FramesPerSecond", "RunFolder"]);
    summaryRows{i} = row;
end

comparisonTable = vertcat(summaryRows{:});

outputDir = fullfile(projectRoot, "results", "classical_method_comparison");
if ~isfolder(outputDir)
    mkdir(outputDir);
end
timestamp = string(datetime("now", Format="yyyyMMdd_HHmmss"));
tablePath = fullfile(outputDir, "cfd_methods_" + timestamp + ".csv");
writetable(comparisonTable, tablePath);

disp(comparisonTable);
fprintf("Classical method comparison table: %s\n", tablePath);
fprintf("Run folders:\n");
for i = 1:numel(runFolders)
    fprintf("  %s\n", runFolders(i));
end

function value = metricMean(summaryTable, metricName)
value = summaryTable.Mean(summaryTable.Metric == metricName);
end
