function thresholds = evaluationThresholds(crackScore, preferredThreshold)
%evaluationThresholds Build a compact adaptive probability threshold sweep.
%
% The fixed candidates keep results comparable between models. Score
% percentiles add candidates inside the probability range actually produced
% by the current image, avoiding an all-empty sweep when a calibrated model
% emits scores entirely below a conventional threshold such as 0.20.

numericClasses = {'double', 'single', 'uint8', 'uint16', 'uint32', 'uint64', ...
    'int8', 'int16', 'int32', 'int64'};
validateattributes(crackScore, numericClasses, ...
    {"2d", "real", "finite", "nonempty", ">=", 0, "<=", 1}, ...
    mfilename, "crackScore");

if nargin < 2 || isempty(preferredThreshold) || isnan(preferredThreshold)
    preferredThreshold = zeros(1, 0);
else
    validateattributes(preferredThreshold, numericClasses, ...
        {"scalar", "real", "finite", ">=", 0, "<=", 1}, ...
        mfilename, "preferredThreshold");
    preferredThreshold = double(preferredThreshold);
end

fixedThresholds = [0.01 0.02 0.03 0.04 0.05 0.075 0.10 0.125 ...
    0.15 0.175 0.20:0.05:0.80 0.90 0.95];
percentileFractions = [0.50 0.70 0.80 0.90 0.95 0.975 0.99 0.995];
adaptiveThresholds = linearPercentiles(double(crackScore(:)), percentileFractions);

thresholds = [fixedThresholds, adaptiveThresholds, preferredThreshold];
thresholds = round(thresholds .* 10000) ./ 10000;
thresholds = thresholds(thresholds > 0 & thresholds <= 1);
thresholds = unique(thresholds(:), "sorted");

end

function values = linearPercentiles(samples, fractions)
samples = sort(samples(:));
sampleCount = numel(samples);
positions = 1 + (sampleCount - 1) .* fractions;
lower = floor(positions);
upper = ceil(positions);
weights = positions - lower;
values = samples(lower)' .* (1 - weights) + samples(upper)' .* weights;
end
