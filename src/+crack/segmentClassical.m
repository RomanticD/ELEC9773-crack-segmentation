function result = segmentClassical(I, cfg)
%segmentClassical Segment road cracks using classical image processing.

if nargin < 2 || isempty(cfg)
    cfg = crack.defaultConfig();
end

[classicalCfg, preprocessCfg] = splitConfig(cfg);
[workImage, scaleDetails] = normalizeWorkingSize(I, classicalCfg);
[enhanced, pre] = crack.preprocessImage(workImage, preprocessCfg);
result = struct();
result.Preprocessed = enhanced;
result.PreprocessDetails = pre;
result.ScaleDetails = scaleDetails;

method = lower(string(classicalCfg.Method));
switch method
    case "sauvola"
        rawMask = segmentSauvola(enhanced, classicalCfg);
    case "canny"
        rawMask = segmentCanny(enhanced, classicalCfg);
    case "otsu"
        rawMask = segmentOtsu(enhanced, classicalCfg);
    otherwise
        error("crack:UnsupportedClassicalMethod", ...
            "Unsupported classical method '%s'. Use sauvola, canny, or otsu.", classicalCfg.Method);
end

mask = logical(rawMask);
if classicalCfg.OpenRadius > 0
    if exist("imopen", "file") == 2
        mask = imopen(mask, strel("disk", classicalCfg.OpenRadius, 0));
    else
        mask = crack.internal.binaryOpen(mask, classicalCfg.OpenRadius);
    end
end

componentFilterFallback = false;
if classicalCfg.MinMajorAxisLength > 0
    if exist("bwconncomp", "file") == 2 && exist("regionprops", "file") == 2
        components = bwconncomp(mask, 8);
        properties = regionprops(components, "Area", "MajorAxisLength");
        keep = [properties.Area] >= max(1, classicalCfg.MinArea) & ...
            [properties.MajorAxisLength] >= classicalCfg.MinMajorAxisLength;
        mask = false(size(mask));
        keptPixels = components.PixelIdxList(keep);
        if ~isempty(keptPixels)
            mask(vertcat(keptPixels{:})) = true;
        end
    else
        mask = crack.internal.filterComponents(mask, classicalCfg.MinArea, ...
            classicalCfg.MinMajorAxisLength);
        componentFilterFallback = true;
    end
elseif classicalCfg.MinArea > 1
    if exist("bwareaopen", "file") == 2
        mask = bwareaopen(mask, classicalCfg.MinArea);
    else
        mask = crack.internal.removeSmallComponents(mask, classicalCfg.MinArea);
    end
end

if classicalCfg.CloseRadius > 0
    if exist("imclose", "file") == 2
        mask = imclose(mask, strel("disk", classicalCfg.CloseRadius, 0));
    else
        mask = crack.internal.binaryClose(mask, classicalCfg.CloseRadius);
    end
end

if exist("bwmorph", "file") == 2
    skeleton = bwmorph(mask, "skel", Inf);
    pruned = bwmorph(skeleton, "spur", classicalCfg.SkeletonPruneIterations);
else
    skeleton = crack.internal.thinZhangSuen(mask, classicalCfg.MaxThinIterations);
    pruned = crack.internal.pruneSkeleton(skeleton, classicalCfg.SkeletonPruneIterations);
end

rawMaskOutput = restoreOriginalSize(rawMask, scaleDetails, classicalCfg.MaskResizeMethod);
maskOutput = restoreOriginalSize(mask, scaleDetails, classicalCfg.MaskResizeMethod);
skeletonOutput = restoreOriginalSize(skeleton, scaleDetails, classicalCfg.MaskResizeMethod);
prunedOutput = restoreOriginalSize(pruned, scaleDetails, classicalCfg.MaskResizeMethod);

result.Method = method;
result.RawMask = rawMaskOutput;
result.Mask = maskOutput;
result.Skeleton = skeletonOutput;
result.PrunedSkeleton = prunedOutput;
result.WorkingRawMask = logical(rawMask);
result.WorkingMask = mask;
result.WorkingSkeleton = logical(skeleton);
result.WorkingPrunedSkeleton = logical(pruned);
result.UsedFallback = pre.UsedFallback || exist("bwmorph", "file") ~= 2 || ...
    exist("bwareaopen", "file") ~= 2 || scaleDetails.UsedFallback || ...
    componentFilterFallback;

end

function [classicalCfg, preprocessCfg] = splitConfig(cfg)
defaultCfg = crack.defaultConfig();
if isfield(cfg, "Classical")
    classicalCfg = cfg.Classical;
else
    classicalCfg = cfg;
end

defaultNames = fieldnames(defaultCfg.Classical);
for i = 1:numel(defaultNames)
    if ~isfield(classicalCfg, defaultNames{i})
        classicalCfg.(defaultNames{i}) = defaultCfg.Classical.(defaultNames{i});
    end
end

if isfield(cfg, "Preprocess")
    preprocessCfg = cfg.Preprocess;
else
    preprocessCfg = defaultCfg.Preprocess;
end
end

function [workImage, details] = normalizeWorkingSize(I, cfg)
originalSize = [size(I, 1), size(I, 2)];
details = struct();
details.Enabled = logical(cfg.ScaleNormalization);
details.OriginalSize = originalSize;
details.WorkingSize = originalSize;
details.RequestedWorkingSize = cfg.WorkingSize;
details.ResizeMethod = string(cfg.ResizeMethod);
details.MaskResizeMethod = string(cfg.MaskResizeMethod);
details.PreserveOrientation = logical(cfg.PreserveOrientation);
details.PreserveAspectRatio = logical(cfg.PreserveAspectRatio);
details.OrientationAdjusted = false;
details.Resized = false;
details.UsedFallback = false;
details.ScaleFactor = [1 1];

if ~details.Enabled
    workImage = I;
    return
end

targetSize = cfg.WorkingSize;
originalIsPortrait = originalSize(1) > originalSize(2);
targetIsPortrait = targetSize(1) > targetSize(2);
if details.PreserveOrientation && originalIsPortrait ~= targetIsPortrait
    targetSize = fliplr(targetSize);
    details.OrientationAdjusted = true;
end
details.RequestedWorkingSize = targetSize;
if details.PreserveAspectRatio
    uniformScale = min(double(targetSize) ./ double(originalSize));
    targetSize = max(1, round(double(originalSize) .* uniformScale));
end
details.WorkingSize = targetSize;
details.ScaleFactor = double(targetSize) ./ double(originalSize);
details.Resized = ~isequal(originalSize, targetSize);
if ~details.Resized
    workImage = I;
    return
end

if exist("imresize", "file") == 2
    workImage = imresize(I, targetSize, details.ResizeMethod);
else
    workImage = crack.internal.resizeNearest(I, targetSize);
    details.UsedFallback = true;
end
end

function BW = restoreOriginalSize(BW, scaleDetails, method)
BW = logical(BW);
if ~scaleDetails.Resized
    return
end

if exist("imresize", "file") == 2
    BW = imresize(BW, scaleDetails.OriginalSize, string(method));
else
    BW = crack.internal.resizeNearest(BW, scaleDetails.OriginalSize);
end
BW = logical(BW);
end

function mask = segmentSauvola(enhanced, cfg)
if exist("adaptthresh", "file") == 2 && exist("imbinarize", "file") == 2
    polarity = "dark";
    if ~cfg.DarkCracks
        polarity = "bright";
    end
    sensitivity = min(max(cfg.SauvolaK, 0.05), 0.95);
    threshold = adaptthresh(enhanced, sensitivity, ...
        ForegroundPolarity=polarity, ...
        NeighborhoodSize=[cfg.WindowSize cfg.WindowSize]);
    mask = imbinarize(enhanced, threshold);
    if cfg.DarkCracks
        mask = ~mask;
    end
else
    mask = crack.internal.sauvolaThreshold(enhanced, cfg.WindowSize, ...
        cfg.SauvolaK, cfg.SauvolaR, cfg.DarkCracks);
end
end

function mask = segmentCanny(enhanced, cfg)
if exist("edge", "file") ~= 2
    error("crack:MissingImageProcessingToolbox", ...
        "Canny segmentation requires edge from Image Processing Toolbox.");
end

if cfg.DarkCracks
    work = imcomplement(enhanced);
else
    work = enhanced;
end
mask = edge(work, "Canny");
end

function mask = segmentOtsu(enhanced, cfg)
if exist("imbinarize", "file") == 2
    level = graythresh(enhanced);
    mask = imbinarize(enhanced, level);
else
    level = crack.internal.otsuThreshold(enhanced);
    mask = enhanced > level;
end
if cfg.DarkCracks
    mask = ~mask;
end
end
