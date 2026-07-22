%tuneClassicalBaseline Search a compact parameter grid for the CFD baseline.

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(projectRoot, "src")));

cfg = crack.defaultConfig(projectRoot);
cfg.DatasetName = "CFD";
cfg.Evaluation.MaxImages = 25;

parameterGrid = struct();
parameterGrid.Sensitivity = [0.10 0.15 0.20 0.25 0.30 0.35 0.40 0.50];
parameterGrid.WindowSize = [25 35 51];
parameterGrid.MinArea = [20 60 120];

[rows, bestRow] = crack.tuneClassicalParameters(cfg, parameterGrid);
outputDir = fullfile(cfg.OutputRoot, "tuning");
if ~isfolder(outputDir)
    mkdir(outputDir);
end

timestamp = string(datetime("now", Format="yyyyMMdd_HHmmss"));
outputPath = fullfile(outputDir, "classical_grid_" + timestamp + ".csv");
writetable(rows, outputPath);

disp(rows(1:min(12, height(rows)), :));
disp(bestRow);
fprintf("Tuning table: %s\n", outputPath);
