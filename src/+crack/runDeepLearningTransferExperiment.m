function [metricsTable, summaryTable, runInfo] = runDeepLearningTransferExperiment(modelPath, cfg, targetDatasetName, targetSplit)
%runDeepLearningTransferExperiment Evaluate a trained U-Net on another dataset.

if nargin < 2 || isempty(cfg)
    cfg = crack.defaultConfig();
end
if nargin < 1 || isempty(modelPath)
    modelPath = cfg.DeepLearning.ModelFile;
end
if nargin < 3 || isempty(targetDatasetName)
    targetDatasetName = "DeepCrack";
end
if nargin < 4 || isempty(targetSplit)
    targetSplit = "test";
end

loaded = load(modelPath, "net", "modelInfo");
net = loaded.net;
modelInfo = struct();
sourceDatasetName = cfg.DeepLearning.DatasetName;
if isfield(loaded, "modelInfo")
    modelInfo = loaded.modelInfo;
    cfg.DeepLearning.ImageSize = modelInfo.ImageSize;
    cfg.DeepLearning.ClassNames = modelInfo.ClassNames;
    if isfield(modelInfo, "DatasetName")
        sourceDatasetName = modelInfo.DatasetName;
    end
end

samples = crack.loadDataset(targetDatasetName, cfg.RootFolder);
targetSplit = string(targetSplit);
if strlength(targetSplit) > 0
    samples = samples(samples.Split == targetSplit, :);
end
if isfinite(cfg.Evaluation.MaxImages)
    samples = samples(1:min(height(samples), cfg.Evaluation.MaxImages), :);
end

timestamp = string(datetime("now", Format="yyyyMMdd_HHmmss"));
runName = "unet_" + sourceDatasetName + "_to_" + string(targetDatasetName) + "_" + timestamp;
outputDir = fullfile(cfg.OutputRoot, "deep_learning_transfer", runName);
predictionDir = fullfile(outputDir, "predictions");
figureDir = fullfile(outputDir, "figures");
mkdir(outputDir);
mkdir(predictionDir);
mkdir(figureDir);

geometryCfg = getGeometryConfig(cfg);
metricRows = cell(height(samples), 1);
componentRows = cell(height(samples), 1);
for i = 1:height(samples)
    I = imread(samples.ImagePath(i));
    truth = crack.readMask(samples.MaskPath(i));
    tic;
    result = crack.segmentDeepLearning(I, net, cfg);
    elapsedSeconds = toc;
    metrics = crack.evaluateMask(result.Mask, truth);
    [geometry, components] = crack.quantifyCracks(result.Mask, ...
        PixelSize=geometryCfg.PixelSize, ...
        MinSegmentLength=geometryCfg.MinSegmentLength, ...
        PruneIterations=geometryCfg.PruneIterations);
    row = crack.metricsStructToTable(crack.mergeStructs(metrics, geometry));
    row.SourceDataset = string(sourceDatasetName);
    row.Dataset = samples.Dataset(i);
    row.Id = samples.Id(i);
    row.Split = samples.Split(i);
    row.ImagePath = samples.ImagePath(i);
    row.MaskPath = samples.MaskPath(i);
    row.ElapsedSeconds = elapsedSeconds;
    row.FramesPerSecond = 1 ./ max(elapsedSeconds, eps);
    metricRows{i} = movevars(row, ["SourceDataset", "Dataset", "Id", "Split", ...
        "ImagePath", "MaskPath"], "Before", 1);
    componentRows{i} = addComponentMetadata(components, sourceDatasetName, samples, i, "U-Net transfer");

    imwrite(result.Mask, fullfile(predictionDir, samples.Id(i) + "_mask.png"));
    if i <= cfg.Evaluation.NumReviewFigures
        reviewResult = struct("Preprocessed", result.ModelInput, ...
            "Mask", result.Mask, "PrunedSkeleton", bwmorph(result.Mask, "skel", Inf));
        crack.createReviewFigure(I, truth, reviewResult, ...
            fullfile(figureDir, samples.Id(i) + "_review.png"), ...
            string(sourceDatasetName) + " to " + samples.Dataset(i) + " " + samples.Id(i));
    end
end

metricsTable = vertcat(metricRows{:});
componentTable = vertcat(componentRows{:});
summaryTable = crack.summarizeMetrics(metricsTable);
writetable(metricsTable, fullfile(outputDir, "metrics.csv"));
writetable(componentTable, fullfile(outputDir, "geometry_components.csv"));
writetable(summaryTable, fullfile(outputDir, "summary.csv"));
save(fullfile(outputDir, "run.mat"), "cfg", "samples", "metricsTable", ...
    "componentTable", "summaryTable", "modelPath", "modelInfo", ...
    "sourceDatasetName", "targetDatasetName", "targetSplit");

runInfo = struct();
runInfo.OutputDir = outputDir;
runInfo.PredictionDir = predictionDir;
runInfo.FigureDir = figureDir;
runInfo.NumSamples = height(samples);
runInfo.SourceDataset = string(sourceDatasetName);
runInfo.TargetDataset = string(targetDatasetName);
runInfo.TargetSplit = targetSplit;
runInfo.CrackThreshold = cfg.DeepLearning.CrackThreshold;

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

function components = addComponentMetadata(components, sourceDatasetName, samples, sampleIndex, methodName)
numComponents = height(components);
components.SourceDataset = repmat(string(sourceDatasetName), numComponents, 1);
components.Dataset = repmat(samples.Dataset(sampleIndex), numComponents, 1);
components.Id = repmat(samples.Id(sampleIndex), numComponents, 1);
components.Split = repmat(samples.Split(sampleIndex), numComponents, 1);
components.Method = repmat(string(methodName), numComponents, 1);
components = movevars(components, ["SourceDataset", "Dataset", "Id", "Split", ...
    "Method"], "Before", 1);
end
