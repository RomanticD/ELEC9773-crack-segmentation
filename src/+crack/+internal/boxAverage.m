function A = boxAverage(I, windowSize)
%boxAverage Local mean filter with replicate padding.

if isscalar(windowSize)
    windowSize = [windowSize windowSize];
end

windowSize = max(1, round(windowSize));
padRows = floor(windowSize(1) / 2);
padCols = floor(windowSize(2) / 2);
kernel = ones(windowSize) ./ prod(windowSize);

P = crack.internal.padReplicate(double(I), padRows, padCols);
A = conv2(P, kernel, "valid");

targetSize = size(I);
if ~isequal(size(A), targetSize)
    A = A(1:targetSize(1), 1:targetSize(2));
end

end
