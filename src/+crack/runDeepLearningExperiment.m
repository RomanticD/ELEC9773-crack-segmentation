function [metricsTable, summaryTable, runInfo] = runDeepLearningExperiment(modelPath, cfg)
%runDeepLearningExperiment Evaluate a trained U-Net on held-out samples.

if nargin < 2 || isempty(cfg)
    cfg = crack.defaultConfig();
end
if nargin < 1 || isempty(modelPath)
    modelPath = cfg.DeepLearning.ModelFile;
end

split = crack.splitDeepLearningSamples(cfg);
samples = split.Test;

timestamp = string(datetime("now", Format="yyyyMMdd_HHmmss"));
runName = "unet_" + cfg.DeepLearning.DatasetName + "_" + timestamp;
outputDir = fullfile(cfg.OutputRoot, "deep_learning", runName);
predictionDir = fullfile(outputDir, "predictions");
figureDir = fullfile(outputDir, "figures");
mkdir(outputDir);
mkdir(predictionDir);
mkdir(figureDir);

loaded = load(modelPath, "net");
net = loaded.net;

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
    row.Dataset = samples.Dataset(i);
    row.Id = samples.Id(i);
    row.Split = samples.Split(i);
    row.ImagePath = samples.ImagePath(i);
    row.MaskPath = samples.MaskPath(i);
    row.ElapsedSeconds = elapsedSeconds;
    row.FramesPerSecond = 1 ./ max(elapsedSeconds, eps);
    metricRows{i} = movevars(row, ["Dataset", "Id", "Split", "ImagePath", ...
        "MaskPath"], "Before", 1);
    componentRows{i} = addComponentMetadata(components, samples, i, "U-Net");

    imwrite(result.Mask, fullfile(predictionDir, samples.Id(i) + "_mask.png"));
    if i <= cfg.Evaluation.NumReviewFigures
        reviewResult = struct("Preprocessed", result.ModelInput, ...
            "Mask", result.Mask, "PrunedSkeleton", bwmorph(result.Mask, "skel", Inf));
        crack.createReviewFigure(I, truth, reviewResult, ...
            fullfile(figureDir, samples.Id(i) + "_review.png"), ...
            samples.Dataset(i) + " " + samples.Id(i) + " U-Net");
    end
end

metricsTable = vertcat(metricRows{:});
componentTable = vertcat(componentRows{:});
summaryTable = crack.summarizeMetrics(metricsTable);
writetable(metricsTable, fullfile(outputDir, "metrics.csv"));
writetable(componentTable, fullfile(outputDir, "geometry_components.csv"));
writetable(summaryTable, fullfile(outputDir, "summary.csv"));
save(fullfile(outputDir, "run.mat"), "cfg", "samples", "metricsTable", ...
    "componentTable", "summaryTable", "modelPath");

runInfo = struct();
runInfo.OutputDir = outputDir;
runInfo.PredictionDir = predictionDir;
runInfo.FigureDir = figureDir;
runInfo.NumSamples = height(samples);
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

function components = addComponentMetadata(components, samples, sampleIndex, methodName)
numComponents = height(components);
components.Dataset = repmat(samples.Dataset(sampleIndex), numComponents, 1);
components.Id = repmat(samples.Id(sampleIndex), numComponents, 1);
components.Split = repmat(samples.Split(sampleIndex), numComponents, 1);
components.Method = repmat(string(methodName), numComponents, 1);
components = movevars(components, ["Dataset", "Id", "Split", "Method"], "Before", 1);
end
