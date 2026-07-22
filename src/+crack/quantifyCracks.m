function [summary, componentTable, skeletonInfo] = quantifyCracks(mask, options)
%quantifyCracks Extract crack geometry and skeleton severity metrics.

arguments
    mask
    options.PixelSize (1, 1) double {mustBePositive} = 1
    options.MinSegmentLength (1, 1) double {mustBeNonnegative} = 1
    options.PruneIterations (1, 1) double {mustBeInteger, mustBeNonnegative} = 0
end

mask = logical(mask);
if exist("bwmorph", "file") == 2
    skeleton = bwmorph(mask, "skel", Inf);
    if options.PruneIterations > 0
        skeleton = bwmorph(skeleton, "spur", options.PruneIterations);
    end
else
    skeleton = crack.internal.thinZhangSuen(mask, 160);
    if options.PruneIterations > 0
        skeleton = crack.internal.pruneSkeleton(skeleton, options.PruneIterations);
    end
end

neighborCount = conv2(double(skeleton), ones(3), "same") - double(skeleton);
branchPoints = skeleton & neighborCount >= 3;
endPoints = skeleton & neighborCount == 1;

if exist("bwdist", "file") == 2
    distanceMap = bwdist(~mask);
else
    distanceMap = NaN(size(mask));
end

componentTable = componentGeometry(skeleton, branchPoints, endPoints, distanceMap, ...
    options.PixelSize, options.MinSegmentLength);
summary = summarizeGeometry(mask, skeleton, branchPoints, endPoints, ...
    distanceMap, componentTable, options.PixelSize);

skeletonInfo = struct();
skeletonInfo.Skeleton = skeleton;
skeletonInfo.BranchPoints = branchPoints;
skeletonInfo.EndPoints = endPoints;
skeletonInfo.DistanceMap = distanceMap;

end

function componentTable = componentGeometry(skeleton, branchPoints, endPoints, ...
    distanceMap, pixelSize, minSegmentLength)
componentTable = emptyComponentTable();
if ~any(skeleton, "all")
    return
end

cc = bwconncomp(skeleton, 8);
componentRows = cell(cc.NumObjects, 1);
rowIndex = 0;
for k = 1:cc.NumObjects
    pixelIdx = cc.PixelIdxList{k};
    lengthPixels = numel(pixelIdx);
    if lengthPixels < minSegmentLength
        continue
    end

    rowIndex = rowIndex + 1;
    componentMask = false(size(skeleton));
    componentMask(pixelIdx) = true;
    props = regionprops(componentMask, "Orientation");
    if isempty(props)
        orientationDegrees = NaN;
    else
        orientationDegrees = props(1).Orientation;
    end

    widthPixels = 2 .* distanceMap(pixelIdx);
    componentRows{rowIndex} = table( ...
        rowIndex, ...
        lengthPixels, ...
        lengthPixels .* pixelSize, ...
        mean(widthPixels, "omitmissing"), ...
        mean(widthPixels, "omitmissing") .* pixelSize, ...
        orientationDegrees, ...
        nnz(branchPoints(pixelIdx)), ...
        nnz(endPoints(pixelIdx)), ...
        'VariableNames', ["ComponentId", "LengthPixels", "LengthPhysical", ...
        "MeanWidthPixels", "MeanWidthPhysical", "OrientationDegrees", ...
        "BranchPointCount", "EndPointCount"]);
end

if rowIndex > 0
    componentTable = vertcat(componentRows{1:rowIndex});
end
end

function summary = summarizeGeometry(mask, skeleton, branchPoints, endPoints, ...
    distanceMap, componentTable, pixelSize)
summary = struct();
summary.CrackAreaPixels = nnz(mask);
summary.CrackDensity = nnz(mask) ./ numel(mask);
summary.SkeletonLengthPixels = nnz(skeleton);
summary.SkeletonLengthPhysical = nnz(skeleton) .* pixelSize;
summary.BranchPointCount = nnz(branchPoints);
summary.EndPointCount = nnz(endPoints);
summary.ComponentCount = height(componentTable);
if any(skeleton, "all")
    widths = 2 .* distanceMap(skeleton);
    summary.MeanCrackWidthPixels = mean(widths, "omitmissing");
    summary.MeanCrackWidthPhysical = summary.MeanCrackWidthPixels .* pixelSize;
else
    summary.MeanCrackWidthPixels = NaN;
    summary.MeanCrackWidthPhysical = NaN;
end

if isempty(componentTable)
    summary.TotalSegmentLengthPixels = 0;
    summary.TotalSegmentLengthPhysical = 0;
    summary.MeanSegmentLengthPixels = NaN;
    summary.MeanSegmentLengthPhysical = NaN;
    summary.DominantOrientationDegrees = NaN;
else
    summary.TotalSegmentLengthPixels = sum(componentTable.LengthPixels);
    summary.TotalSegmentLengthPhysical = sum(componentTable.LengthPhysical);
    summary.MeanSegmentLengthPixels = mean(componentTable.LengthPixels, "omitmissing");
    summary.MeanSegmentLengthPhysical = mean(componentTable.LengthPhysical, "omitmissing");
    [~, longestIdx] = max(componentTable.LengthPixels);
    summary.DominantOrientationDegrees = componentTable.OrientationDegrees(longestIdx);
end
end

function componentTable = emptyComponentTable()
componentTable = table('Size', [0 8], ...
    'VariableTypes', repmat("double", 1, 8), ...
    'VariableNames', ["ComponentId", "LengthPixels", "LengthPhysical", ...
    "MeanWidthPixels", "MeanWidthPhysical", "OrientationDegrees", ...
    "BranchPointCount", "EndPointCount"]);
end
