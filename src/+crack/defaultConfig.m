function cfg = defaultConfig(rootFolder)
%defaultConfig Configuration shared by scripts, tests, and the app.

if nargin < 1 || isempty(rootFolder)
    rootFolder = crack.projectRoot();
end

cfg = struct();
cfg.RootFolder = char(rootFolder);
cfg.DatasetName = "CFD";
cfg.OutputRoot = fullfile(cfg.RootFolder, "results");
cfg.ModelRoot = fullfile(cfg.RootFolder, "models");
cfg.RandomSeed = 42;

cfg.Preprocess = struct();
cfg.Preprocess.GaussianSigma = 1.2;
cfg.Preprocess.ClaheTiles = [8 8];
cfg.Preprocess.ClaheBins = 256;
cfg.Preprocess.ClaheClipLimit = 0.015;
cfg.Preprocess.EnhancementBlend = 0.85;

cfg.Classical = struct();
cfg.Classical.ProfileName = "baseline-v1";
cfg.Classical.Method = "sauvola";
cfg.Classical.DarkCracks = true;
cfg.Classical.ScaleNormalization = true;
cfg.Classical.WorkingSize = [480 640];
cfg.Classical.PreserveOrientation = true;
cfg.Classical.PreserveAspectRatio = false;
cfg.Classical.ResizeMethod = "bilinear";
cfg.Classical.MaskResizeMethod = "nearest";
cfg.Classical.WindowSize = 25;
cfg.Classical.SauvolaK = 0.25;
cfg.Classical.SauvolaR = 0.50;
cfg.Classical.MinArea = 120;
cfg.Classical.MinMajorAxisLength = 0;
cfg.Classical.CloseRadius = 1;
cfg.Classical.OpenRadius = 0;
cfg.Classical.SkeletonPruneIterations = 6;
cfg.Classical.MaxThinIterations = 160;

cfg.Evaluation = struct();
cfg.Evaluation.MaxImages = inf;
cfg.Evaluation.Split = "";
cfg.Evaluation.DatasetVariant = "crops";
cfg.Evaluation.SavePredictions = true;
cfg.Evaluation.SaveFigures = true;
cfg.Evaluation.NumReviewFigures = 8;

cfg.Geometry = struct();
cfg.Geometry.PixelSize = 1;
cfg.Geometry.MinSegmentLength = 20;
cfg.Geometry.PruneIterations = 6;

cfg.DeepLearning = struct();
cfg.DeepLearning.DatasetName = "DeepCrack";
cfg.DeepLearning.ImageSize = [128 128 3];
cfg.DeepLearning.ClassNames = ["background", "crack"];
cfg.DeepLearning.EncoderDepth = 3;
cfg.DeepLearning.NumFirstEncoderFilters = 16;
cfg.DeepLearning.MaxEpochs = 8;
cfg.DeepLearning.MiniBatchSize = 4;
cfg.DeepLearning.InitialLearnRate = 1e-3;
cfg.DeepLearning.ValidationFrequency = 20;
cfg.DeepLearning.TrainingLimit = 120;
cfg.DeepLearning.ValidationLimit = 40;
cfg.DeepLearning.TestLimit = 60;
cfg.DeepLearning.ExecutionEnvironment = "auto";
cfg.DeepLearning.Plots = "none";
cfg.DeepLearning.ModelFile = fullfile(cfg.ModelRoot, "unet_deepcrack.mat");
cfg.DeepLearning.CrackThreshold = 0.30;
cfg.DeepLearning.PostprocessMinArea = 0;
cfg.DeepLearning.InferenceMode = "resize";
cfg.DeepLearning.TileSize = cfg.DeepLearning.ImageSize(1:2);
cfg.DeepLearning.TileOverlapFraction = 0.50;
cfg.DeepLearning.Augmentation = struct();
cfg.DeepLearning.Augmentation.Enabled = false;
cfg.DeepLearning.Augmentation.HorizontalFlipProbability = 0.50;
cfg.DeepLearning.Augmentation.VerticalFlipProbability = 0.20;
cfg.DeepLearning.Augmentation.Rotate90Probability = 0.50;
cfg.DeepLearning.Augmentation.BrightnessJitter = 0.15;
cfg.DeepLearning.Augmentation.ContrastJitter = 0.20;
cfg.DeepLearning.Augmentation.GammaRange = [0.80 1.25];
cfg.DeepLearning.Augmentation.NoiseProbability = 0.35;
cfg.DeepLearning.Augmentation.GaussianNoiseVariance = 0.0015;

end
