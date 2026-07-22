%tuneClassicalCrack500 Quick CRACK500 classical parameter search.

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(projectRoot, "src")));

cfg = crack.defaultConfig(projectRoot);
cfg.DatasetName = "CRACK500";
cfg.Evaluation.Split = "val";
validationSubsetSize = 120;
testSubsetSize = 40;
cfg.Evaluation.MaxImages = validationSubsetSize;
cfg.Evaluation.NumReviewFigures = 0;

parameterGrid = struct();
parameterGrid.Sensitivity = [0.08 0.10 0.12 0.15 0.18 0.22];
parameterGrid.WindowSize = [35 51 75 101];
parameterGrid.MinArea = [250 500 1000 1500];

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
testCfg.Evaluation.MaxImages = testSubsetSize;
testCfg.Evaluation.NumReviewFigures = 4;
testCfg.Classical.SauvolaK = bestRow.Sensitivity;
testCfg.Classical.WindowSize = bestRow.WindowSize;
testCfg.Classical.MinArea = bestRow.MinArea;

[~, summaryTable, runInfo] = crack.runClassicalExperiment(testCfg);

disp(tuningTable(1:min(12, height(tuningTable)), :));
disp(summaryTable);
fprintf("Best validation parameters: sensitivity=%.2f, window=%d, minArea=%d\n", ...
    bestRow.Sensitivity, bestRow.WindowSize, bestRow.MinArea);
fprintf("Quick tuning used %d validation images and %d test images.\n", ...
    validationSubsetSize, testSubsetSize);
fprintf("Tuning table: %s\n", outputPath);
fprintf("Quick tuned CRACK500 test evaluation: %s\n", runInfo.OutputDir);
