function result = segmentDeepLearning(I, netOrModelPath, cfg)
%segmentDeepLearning Segment cracks using a trained U-Net model.

if nargin < 3 || isempty(cfg)
    cfg = crack.defaultConfig();
end

if ischar(netOrModelPath) || isstring(netOrModelPath)
    [net, modelMetadata] = crack.loadDeepLearningModel(netOrModelPath);
    if ~isempty(modelMetadata.ImageSize)
        cfg.DeepLearning.ImageSize = modelMetadata.ImageSize;
        cfg.DeepLearning.TileSize = modelMetadata.ImageSize(1:2);
    end
    if ~isempty(modelMetadata.ClassNames)
        cfg.DeepLearning.ClassNames = modelMetadata.ClassNames;
    end
    if ~isnan(modelMetadata.CrackThreshold)
        cfg.DeepLearning.CrackThreshold = modelMetadata.CrackThreshold;
    end
    if strlength(modelMetadata.InferenceMode) > 0
        cfg.DeepLearning.InferenceMode = modelMetadata.InferenceMode;
    end
else
    net = netOrModelPath;
end

scoreResult = crack.predictDeepLearningScores(I, net, cfg);
threshold = cfg.DeepLearning.CrackThreshold;
mask = scoreResult.CrackScore >= threshold;
if cfg.DeepLearning.PostprocessMinArea > 0
    mask = bwareaopen(mask, cfg.DeepLearning.PostprocessMinArea);
end

result = struct();
result.Mask = logical(mask);
result.CrackScore = scoreResult.CrackScore;
result.Labels = scoreResult.Labels;
result.Score = scoreResult.Score;
result.AllScores = scoreResult.AllScores;
result.ModelInput = scoreResult.ModelInput;
result.Threshold = threshold;

end
