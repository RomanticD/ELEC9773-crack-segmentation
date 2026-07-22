function threshold = otsuThreshold(I, numBins)
%otsuThreshold Compute a global Otsu threshold for data in [0, 1].

if nargin < 2 || isempty(numBins)
    numBins = 256;
end

I = crack.internal.normalize01(I);
counts = histcounts(I(:), linspace(0, 1, numBins + 1));
prob = counts ./ max(sum(counts), eps);
omega = cumsum(prob);
binMeans = (0:numBins - 1) ./ max(numBins - 1, 1);
mu = cumsum(prob .* binMeans);
muTotal = mu(end);

between = (muTotal .* omega - mu).^2 ./ max(omega .* (1 - omega), eps);
[~, idx] = max(between);
threshold = binMeans(idx);

end
