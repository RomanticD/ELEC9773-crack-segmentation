function [cfg, profile] = applyClassicalProfile(cfg, datasetName, datasetVariant)
%applyClassicalProfile Apply a validated dataset-specific classical preset.

if nargin < 1 || isempty(cfg)
    cfg = crack.defaultConfig();
end
if nargin < 2 || strlength(string(datasetName)) == 0
    if isfield(cfg, "DatasetName")
        datasetName = cfg.DatasetName;
    else
        datasetName = "CFD";
    end
end
if nargin < 3 || strlength(string(datasetVariant)) == 0
    datasetVariant = "crops";
    if isfield(cfg, "Evaluation") && ...
            isfield(cfg.Evaluation, "DatasetVariant")
        datasetVariant = cfg.Evaluation.DatasetVariant;
    end
end

datasetName = string(datasetName);
datasetVariant = lower(string(datasetVariant));
if ~isscalar(datasetName) || ~isscalar(datasetVariant)
    error("crack:InvalidClassicalProfile", ...
        "Dataset name and variant must be scalar text values.");
end

rootFolder = crack.projectRoot();
if isfield(cfg, "RootFolder") && strlength(string(cfg.RootFolder)) > 0
    rootFolder = cfg.RootFolder;
end
defaults = crack.defaultConfig(rootFolder);

% Reset both coupled sections before applying a profile. This prevents the
% crop preprocessing settings from leaking into another dataset after a UI
% dataset switch, while leaving evaluation, output, and model settings alone.
cfg.Preprocess = defaults.Preprocess;
cfg.Classical = defaults.Classical;

profileName = "baseline-v1";
if lower(datasetName) == "crack500"
    switch datasetVariant
        case "crops"
            profileName = "crack500-crops-v2";
            cfg.Preprocess.GaussianSigma = 2.0;
            cfg.Preprocess.EnhancementBlend = 0.50;
            cfg.Classical.SauvolaK = 0.20;
            cfg.Classical.WindowSize = 125;
            cfg.Classical.MinArea = 1500;
            cfg.Classical.MinMajorAxisLength = 0;
            cfg.Classical.CloseRadius = 4;
        case "full"
            profileName = "crack500-full-v2";
            cfg.Classical.SauvolaK = 0.05;
            cfg.Classical.WindowSize = 51;
            cfg.Classical.MinArea = 100;
            cfg.Classical.MinMajorAxisLength = 60;
            cfg.Classical.CloseRadius = 4;
        otherwise
            error("crack:UnsupportedDatasetVariant", ...
                "Unsupported CRACK500 variant '%s'. Use crops or full.", ...
                datasetVariant);
    end
end

cfg.Classical.ProfileName = profileName;
cfg.DatasetName = datasetName;
if ~isfield(cfg, "Evaluation")
    cfg.Evaluation = defaults.Evaluation;
end
cfg.Evaluation.DatasetVariant = datasetVariant;

profile = struct();
profile.Name = profileName;
profile.Dataset = datasetName;
profile.Variant = datasetVariant;
profile.Preprocess = cfg.Preprocess;
profile.Classical = cfg.Classical;

end
