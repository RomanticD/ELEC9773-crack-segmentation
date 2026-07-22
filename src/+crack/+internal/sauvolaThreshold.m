function BW = sauvolaThreshold(I, windowSize, k, dynamicRange, darkForeground)
%sauvolaThreshold Adaptive threshold for dark or bright thin structures.

if nargin < 2 || isempty(windowSize)
    windowSize = 35;
end
if nargin < 3 || isempty(k)
    k = 0.2;
end
if nargin < 4 || isempty(dynamicRange)
    dynamicRange = 0.5;
end
if nargin < 5 || isempty(darkForeground)
    darkForeground = true;
end

I = crack.internal.normalize01(I);
windowSize = max(3, 2 * floor(windowSize / 2) + 1);
meanLocal = crack.internal.boxAverage(I, windowSize);
meanSquares = crack.internal.boxAverage(I.^2, windowSize);
stdLocal = sqrt(max(meanSquares - meanLocal.^2, 0));
threshold = meanLocal .* (1 + k .* (stdLocal ./ dynamicRange - 1));

if darkForeground
    BW = I < threshold;
else
    BW = I > threshold;
end

end
