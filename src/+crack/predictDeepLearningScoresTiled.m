function scoreResult = predictDeepLearningScoresTiled(I, net, cfg)
%predictDeepLearningScoresTiled Return U-Net crack scores from overlapping tiles.

if nargin < 3 || isempty(cfg)
    cfg = crack.defaultConfig();
end

originalSize = [size(I, 1), size(I, 2)];
work = im2single(I);
if ismatrix(work)
    work = repmat(work, 1, 1, 3);
end
work = work(:,:,1:3);

[tileSize, stride] = tiledInferenceGeometry(cfg);
height = originalSize(1);
width = originalSize(2);
yStarts = tileStarts(height, tileSize(1), stride(1));
xStarts = tileStarts(width, tileSize(2), stride(2));

scoreSum = zeros(height, width, "single");
weightSum = zeros(height, width, "single");
labelSmall = categorical.empty(0, 0);
scoreSmall = [];
allScoresSmall = [];

for yi = 1:numel(yStarts)
    y1 = yStarts(yi);
    y2 = min(height, y1 + tileSize(1) - 1);
    for xi = 1:numel(xStarts)
        x1 = xStarts(xi);
        x2 = min(width, x1 + tileSize(2) - 1);
        tile = work(y1:y2, x1:x2, :);
        validSize = [size(tile, 1), size(tile, 2)];

        if validSize(1) ~= tileSize(1) || validSize(2) ~= tileSize(2)
            paddedTile = zeros(tileSize(1), tileSize(2), 3, "single");
            paddedTile(1:validSize(1), 1:validSize(2), :) = tile;
            tile = paddedTile;
        end

        [labels, score, allScores] = semanticseg(tile, net, ...
            Classes=cellstr(cfg.DeepLearning.ClassNames), ...
            ExecutionEnvironment=cfg.DeepLearning.ExecutionEnvironment);
        crackIndex = crack.crackClassIndex(cfg.DeepLearning.ClassNames, size(allScores, 3));
        crackTile = single(allScores(1:validSize(1), 1:validSize(2), crackIndex));
        scoreSum(y1:y2, x1:x2) = scoreSum(y1:y2, x1:x2) + crackTile;
        weightSum(y1:y2, x1:x2) = weightSum(y1:y2, x1:x2) + 1;

        if isempty(allScoresSmall)
            labelSmall = labels;
            scoreSmall = score;
            allScoresSmall = allScores;
        end
    end
end

crackScore = scoreSum ./ max(weightSum, eps("single"));
crackScore = min(max(crackScore, 0), 1);

scoreResult = struct();
scoreResult.CrackScore = crackScore;
scoreResult.Labels = labelSmall;
scoreResult.Score = scoreSmall;
scoreResult.AllScores = allScoresSmall;
scoreResult.ModelInput = work;

end

function starts = tileStarts(fullLength, tileLength, stride)
if fullLength <= tileLength
    starts = 1;
    return
end

starts = 1:stride:(fullLength - tileLength + 1);
lastStart = fullLength - tileLength + 1;
if starts(end) ~= lastStart
    starts = [starts, lastStart];
end
starts = unique(starts, "stable");
end

function [tileSize, stride] = tiledInferenceGeometry(cfg)
modelSize = cfg.DeepLearning.ImageSize(1:2);
tileSize = modelSize;
if isfield(cfg.DeepLearning, "TileSize")
    configuredTileSize = cfg.DeepLearning.TileSize;
    if numel(configuredTileSize) >= 2
        tileSize = configuredTileSize(1:2);
    end
end

overlapFraction = 0.5;
if isfield(cfg.DeepLearning, "TileOverlapFraction")
    overlapFraction = cfg.DeepLearning.TileOverlapFraction;
end
overlapFraction = min(max(overlapFraction, 0), 0.9);
stride = max(1, round(tileSize .* (1 - overlapFraction)));
end
