%tuneUnetCfdTiled Tune tiled U-Net inference thresholds on full CFD.

cfg = crack.defaultConfig();
samples = crack.loadDataset("CFD", cfg.RootFolder);

models = table( ...
    ["DeepCrack full"; "CRACK500 augmented"], ...
    [fullfile(cfg.ModelRoot, "unet_deepcrack_full.mat"); ...
     fullfile(cfg.ModelRoot, "unet_crack500_augmented.mat")], ...
    'VariableNames', ["ModelName", "ModelPath"]);

thresholds = [0.01 0.02 0.03 0.04 0.05 0.075 0.10 0.125 0.15 0.175 0.20 0.25 0.30 0.35];
timestamp = string(datetime("now", Format="yyyyMMdd_HHmmss"));
outputDir = fullfile(cfg.OutputRoot, "deep_learning_thresholds");
if ~isfolder(outputDir)
    mkdir(outputDir);
end

rows = cell(height(models) * numel(thresholds), 1);
rowIndex = 0;
for modelIndex = 1:height(models)
    modelPath = models.ModelPath(modelIndex);
    assert(isfile(modelPath), "crack:ModelNotFound", "Model not found: %s", modelPath);

    loaded = load(modelPath, "net", "modelInfo");
    modelCfg = cfg;
    modelCfg.DeepLearning.ImageSize = loaded.modelInfo.ImageSize;
    modelCfg.DeepLearning.ClassNames = loaded.modelInfo.ClassNames;
    modelCfg.DeepLearning.InferenceMode = "tiled";
    modelCfg.DeepLearning.TileSize = loaded.modelInfo.ImageSize(1:2);
    modelCfg.DeepLearning.TileOverlapFraction = 0.50;

    precision = nan(height(samples), numel(thresholds));
    recall = zeros(height(samples), numel(thresholds));
    f1 = zeros(height(samples), numel(thresholds));
    iou = zeros(height(samples), numel(thresholds));
    predictedFraction = zeros(height(samples), numel(thresholds));
    emptyMask = false(height(samples), numel(thresholds));
    maxScore = zeros(height(samples), 1);
    elapsed = zeros(height(samples), 1);

    fprintf("Tuning %s on %d CFD samples using tiled inference\\n", ...
        models.ModelName(modelIndex), height(samples));
    for sampleIndex = 1:height(samples)
        I = imread(samples.ImagePath(sampleIndex));
        truth = crack.readMask(samples.MaskPath(sampleIndex));
        tic;
        scoreResult = crack.predictDeepLearningScores(I, loaded.net, modelCfg);
        elapsed(sampleIndex) = toc;
        maxScore(sampleIndex) = max(scoreResult.CrackScore(:));

        for thresholdIndex = 1:numel(thresholds)
            mask = scoreResult.CrackScore >= thresholds(thresholdIndex);
            metrics = crack.evaluateMask(mask, truth);
            precision(sampleIndex, thresholdIndex) = metrics.Precision;
            recall(sampleIndex, thresholdIndex) = metrics.Recall;
            f1(sampleIndex, thresholdIndex) = metrics.F1;
            iou(sampleIndex, thresholdIndex) = metrics.IoU;
            predictedFraction(sampleIndex, thresholdIndex) = metrics.PredictedCrackFraction;
            emptyMask(sampleIndex, thresholdIndex) = nnz(mask) == 0;
        end

        if mod(sampleIndex, 10) == 0 || sampleIndex == height(samples)
            fprintf("  %s: %d/%d samples\\n", models.ModelName(modelIndex), ...
                sampleIndex, height(samples));
        end
    end

    for thresholdIndex = 1:numel(thresholds)
        rowIndex = rowIndex + 1;
        rows{rowIndex} = table( ...
            models.ModelName(modelIndex), string(modelPath), thresholds(thresholdIndex), ...
            mean(precision(:, thresholdIndex), "omitnan"), ...
            mean(recall(:, thresholdIndex)), ...
            mean(f1(:, thresholdIndex)), ...
            mean(iou(:, thresholdIndex)), ...
            mean(predictedFraction(:, thresholdIndex)), ...
            sum(emptyMask(:, thresholdIndex)), ...
            mean(maxScore), median(maxScore), max(maxScore), ...
            mean(elapsed), 1 / max(mean(elapsed), eps), ...
            height(samples), ...
            'VariableNames', ["ModelName", "ModelPath", "Threshold", ...
            "Precision", "Recall", "F1", "IoU", "PredictedCrackFraction", ...
            "EmptyMasks", "MeanMaxScore", "MedianMaxScore", "DatasetMaxScore", ...
            "ElapsedSeconds", "FramesPerSecond", "Samples"]);
    end
end

thresholdTable = vertcat(rows{:});
thresholdTable = sortrows(thresholdTable, ["ModelName", "F1"], ["ascend", "descend"]);
outputPath = fullfile(outputDir, "unet_cfd_tiled_thresholds_" + timestamp + ".csv");
writetable(thresholdTable, outputPath);

disp(thresholdTable);
fprintf("CFD tiled U-Net threshold table: %s\\n", outputPath);
