function scoreResult = predictDeepLearningScores(I, net, cfg)
%predictDeepLearningScores Return U-Net crack probability scores.

if nargin < 3 || isempty(cfg)
    cfg = crack.defaultConfig();
end

if isfield(cfg.DeepLearning, "InferenceMode") && cfg.DeepLearning.InferenceMode == "tiled"
    scoreResult = crack.predictDeepLearningScoresTiled(I, net, cfg);
    return
end

originalSize = [size(I, 1), size(I, 2)];
work = im2single(I);
if ismatrix(work)
    work = repmat(work, 1, 1, 3);
end
work = work(:,:,1:3);
work = imresize(work, cfg.DeepLearning.ImageSize(1:2), "bilinear");

[labels, score, allScores] = semanticseg(work, net, ...
    Classes=cellstr(cfg.DeepLearning.ClassNames), ...
    ExecutionEnvironment=cfg.DeepLearning.ExecutionEnvironment);

crackIndex = crack.crackClassIndex(cfg.DeepLearning.ClassNames, size(allScores, 3));

crackScoreSmall = allScores(:,:,crackIndex);
crackScore = imresize(crackScoreSmall, originalSize, "bilinear");
crackScore = min(max(crackScore, 0), 1);

scoreResult = struct();
scoreResult.CrackScore = crackScore;
scoreResult.Labels = labels;
scoreResult.Score = score;
scoreResult.AllScores = allScores;
scoreResult.ModelInput = work;

end
