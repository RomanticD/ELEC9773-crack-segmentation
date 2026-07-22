function mask = readMask(maskPath, foregroundValue)
%readMask Read a ground-truth crack mask as a logical array.

if nargin < 2
    foregroundValue = [];
end

raw = imread(maskPath);
if ndims(raw) == 3
    raw = crack.internal.toGrayDouble(raw);
end

if islogical(raw)
    mask = raw;
elseif isempty(foregroundValue)
    values = unique(raw(:));
    if numel(values) <= 2
        mask = raw == max(values);
    else
        mask = raw > 0;
    end
else
    mask = raw == foregroundValue;
end

mask = logical(mask);

end
