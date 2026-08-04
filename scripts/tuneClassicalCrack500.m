%tuneClassicalCrack500 Tune classical segmentation on CRACK500 full images.

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(projectRoot, "src")));

cfg = crack.defaultConfig(projectRoot);
cfg.DatasetName = "CRACK500";
cfg.Evaluation.Split = "val";
cfg.Evaluation.DatasetVariant = "full";
cfg.Evaluation.MaxImages = inf;
cfg.Evaluation.NumReviewFigures = 0;
[cfg, ~] = crack.applyClassicalProfile(cfg, "CRACK500", "full");

parameterGrid = struct();
parameterGrid.Sensitivity = [0.05 0.08 0.10];
parameterGrid.WindowSize = [35 51 75];
parameterGrid.MinArea = [60 100 200];
parameterGrid.MinMajorAxisLength = [40 60 80];
parameterGrid.CloseRadius = [2 4 6];

[tuningTable, bestRow] = crack.tuneClassicalParameters(cfg, parameterGrid);

outputDir = fullfile(cfg.OutputRoot, "tuning");
if ~isfolder(outputDir)
    mkdir(outputDir);
end

timestamp = string(datetime("now", Format="yyyyMMdd_HHmmss"));
outputPath = fullfile(outputDir, "classical_crack500_quick_grid_" + timestamp + ".csv");
writetable(tuningTable, outputPath);

testCfg = cfg;
testCfg.Evaluation.Split = "test";
testCfg.Evaluation.MaxImages = inf;
testCfg.Evaluation.NumReviewFigures = 4;
testCfg.Classical.SauvolaK = bestRow.Sensitivity;
testCfg.Classical.WindowSize = bestRow.WindowSize;
testCfg.Classical.MinArea = bestRow.MinArea;
testCfg.Classical.MinMajorAxisLength = bestRow.MinMajorAxisLength;
testCfg.Classical.CloseRadius = bestRow.CloseRadius;

[~, summaryTable, runInfo] = crack.runClassicalExperiment(testCfg);

disp(tuningTable(1:min(12, height(tuningTable)), :));
disp(summaryTable);
fprintf("Best validation parameters: sensitivity=%.2f, window=%d, " + ...
    "minArea=%d, minMajorAxis=%g, closeRadius=%d\n", ...
    bestRow.Sensitivity, bestRow.WindowSize, bestRow.MinArea, ...
    bestRow.MinMajorAxisLength, bestRow.CloseRadius);
fprintf("Full-image tuning used all validation and test images.\n");
fprintf("Tuning table: %s\n", outputPath);
fprintf("Full CRACK500 test evaluation: %s\n", runInfo.OutputDir);
