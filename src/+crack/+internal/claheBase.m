function J = claheBase(I, numTiles, numBins, clipLimit)
%claheBase Contrast-limited adaptive histogram equalization in base MATLAB.

if nargin < 2 || isempty(numTiles)
    numTiles = [8 8];
end
if nargin < 3 || isempty(numBins)
    numBins = 256;
end
if nargin < 4 || isempty(clipLimit)
    clipLimit = 0.015;
end

I = crack.internal.normalize01(I);
numTiles = max([1 1], round(numTiles));
numBins = max(16, round(numBins));
[rows, cols] = size(I);
rowEdges = unique(round(linspace(1, rows + 1, numTiles(1) + 1)));
colEdges = unique(round(linspace(1, cols + 1, numTiles(2) + 1)));
if rowEdges(end) ~= rows + 1
    rowEdges(end + 1) = rows + 1;
end
if colEdges(end) ~= cols + 1
    colEdges(end + 1) = cols + 1;
end

J = zeros(rows, cols);
edges = linspace(0, 1, numBins + 1);

for r = 1:numel(rowEdges) - 1
    rr = rowEdges(r):rowEdges(r + 1) - 1;
    for c = 1:numel(colEdges) - 1
        cc = colEdges(c):colEdges(c + 1) - 1;
        tile = I(rr, cc);
        counts = histcounts(tile(:), edges);
        counts = clipHistogram(counts, clipLimit, numel(tile));
        cdf = cumsum(counts);
        cdf = cdf ./ max(cdf(end), eps);
        bins = min(numBins, max(1, floor(tile .* (numBins - 1)) + 1));
        J(rr, cc) = reshape(cdf(bins), size(tile));
    end
end

end

function counts = clipHistogram(counts, clipLimit, numPixels)
if clipLimit <= 0
    return
end

clipCount = max(1, round(clipLimit * numPixels));
excess = sum(max(0, counts - clipCount));
counts = min(counts, clipCount);

baseAdd = floor(excess / numel(counts));
remainder = excess - baseAdd * numel(counts);
counts = counts + baseAdd;
if remainder > 0
    counts(1:remainder) = counts(1:remainder) + 1;
end

end
