function [metricsTable, summaryTable, runInfo] = runClassicalExperiment(cfg)
%runClassicalExperiment Run the classical pipeline over a dataset split.

if nargin < 1 || isempty(cfg)
    cfg = crack.defaultConfig();
end

rng(cfg.RandomSeed, "twister");
datasetVariant = "crops";
if isfield(cfg.Evaluation, "DatasetVariant")
    datasetVariant = string(cfg.Evaluation.DatasetVariant);
end
samples = crack.loadDataset(cfg.DatasetName, cfg.RootFolder, datasetVariant);
if isfield(cfg.Evaluation, "Split") && strlength(string(cfg.Evaluation.Split)) > 0
    samples = samples(samples.Split == string(cfg.Evaluation.Split), :);
end

if isfinite(cfg.Evaluation.MaxImages)
    samples = samples(1:min(height(samples), cfg.Evaluation.MaxImages), :);
end

timestamp = string(datetime("now", Format="yyyyMMdd_HHmmss"));
variantSuffix = "";
if lower(string(cfg.DatasetName)) == "crack500" && ...
        lower(datasetVariant) == "full"
    variantSuffix = "_full";
end
runName = cfg.DatasetName + "_" + cfg.Classical.Method + variantSuffix + ...
    "_" + timestamp;
outputDir = fullfile(cfg.OutputRoot, "classical", runName);
predictionDir = fullfile(outputDir, "predictions");
figureDir = fullfile(outputDir, "figures");
if ~isfolder(outputDir)
    mkdir(outputDir);
end
if cfg.Evaluation.SavePredictions && ~isfolder(predictionDir)
    mkdir(predictionDir);
end
if cfg.Evaluation.SaveFigures && ~isfolder(figureDir)
    mkdir(figureDir);
end

geometryCfg = getGeometryConfig(cfg);
metricRows = cell(height(samples), 1);
componentRows = cell(height(samples), 1);
elapsedSeconds = zeros(height(samples), 1);

for i = 1:height(samples)
    I = imread(samples.ImagePath(i));
    truth = crack.readMask(samples.MaskPath(i));
    tic;
    result = crack.segmentClassical(I, cfg);
    elapsedSeconds(i) = toc;
    metrics = crack.evaluateMask(result.Mask, truth);
    [geometry, components] = crack.quantifyCracks(result.Mask, ...
        PixelSize=geometryCfg.PixelSize, ...
        MinSegmentLength=geometryCfg.MinSegmentLength, ...
        PruneIterations=geometryCfg.PruneIterations);
    row = crack.metricsStructToTable(crack.mergeStructs(metrics, geometry));
    row.Dataset = samples.Dataset(i);
    row.DatasetVariant = datasetVariant;
    row.ClassicalProfile = string(cfg.Classical.ProfileName);
    row.Id = samples.Id(i);
    row.Split = samples.Split(i);
    row.ImagePath = samples.ImagePath(i);
    row.MaskPath = samples.MaskPath(i);
    row.ElapsedSeconds = elapsedSeconds(i);
    row.UsedFallback = result.UsedFallback;
    row.ScaleNormalization = result.ScaleDetails.Enabled;
    row.PreserveAspectRatio = result.ScaleDetails.PreserveAspectRatio;
    row.MinMajorAxisLength = cfg.Classical.MinMajorAxisLength;
    row.OriginalHeight = result.ScaleDetails.OriginalSize(1);
    row.OriginalWidth = result.ScaleDetails.OriginalSize(2);
    row.WorkingHeight = result.ScaleDetails.WorkingSize(1);
    row.WorkingWidth = result.ScaleDetails.WorkingSize(2);
    metricRows{i} = movevars(row, ["Dataset", "DatasetVariant", ...
        "ClassicalProfile", "Id", ...
        "Split", "ImagePath", "MaskPath"], "Before", 1);
    componentRows{i} = addComponentMetadata(components, samples, i, "Classical");

    if cfg.Evaluation.SavePredictions
        imwrite(result.Mask, fullfile(predictionDir, samples.Id(i) + "_mask.png"));
        imwrite(result.PrunedSkeleton, fullfile(predictionDir, samples.Id(i) + "_skeleton.png"));
    end

    if cfg.Evaluation.SaveFigures && i <= cfg.Evaluation.NumReviewFigures
        figPath = fullfile(figureDir, samples.Id(i) + "_review.png");
        crack.createReviewFigure(I, truth, result, figPath, ...
            samples.Dataset(i) + " " + samples.Id(i));
    end
end

metricsTable = vertcat(metricRows{:});
componentTable = vertcat(componentRows{:});
summaryTable = crack.summarizeMetrics(metricsTable);

writetable(metricsTable, fullfile(outputDir, "metrics.csv"));
writetable(componentTable, fullfile(outputDir, "geometry_components.csv"));
writetable(summaryTable, fullfile(outputDir, "summary.csv"));
save(fullfile(outputDir, "run.mat"), "cfg", "samples", "metricsTable", ...
    "componentTable", "summaryTable");
crack.writeExperimentMarkdown(outputDir, cfg, samples, summaryTable);

runInfo = struct();
runInfo.OutputDir = outputDir;
runInfo.PredictionDir = predictionDir;
runInfo.FigureDir = figureDir;
runInfo.NumSamples = height(samples);
runInfo.RunName = runName;
runInfo.DatasetVariant = datasetVariant;
runInfo.ClassicalProfile = string(cfg.Classical.ProfileName);

end

function geometryCfg = getGeometryConfig(cfg)
defaultCfg = crack.defaultConfig();
geometryCfg = defaultCfg.Geometry;
if isfield(cfg, "Geometry")
    names = fieldnames(cfg.Geometry);
    for i = 1:numel(names)
        geometryCfg.(names{i}) = cfg.Geometry.(names{i});
    end
end
end

function components = addComponentMetadata(components, samples, sampleIndex, methodName)
numComponents = height(components);
components.Dataset = repmat(samples.Dataset(sampleIndex), numComponents, 1);
components.Id = repmat(samples.Id(sampleIndex), numComponents, 1);
components.Split = repmat(samples.Split(sampleIndex), numComponents, 1);
components.Method = repmat(string(methodName), numComponents, 1);
components = movevars(components, ["Dataset", "Id", "Split", "Method"], "Before", 1);
end
