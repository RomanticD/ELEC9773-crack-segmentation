function RGB = overlayMask(I, mask, color, alpha)
%overlayMask Blend a binary mask over an image for review figures.

if nargin < 3 || isempty(color)
    color = [1 0 0];
end
if nargin < 4 || isempty(alpha)
    alpha = 0.45;
end

grayOrRgb = im2double(I);
if ismatrix(grayOrRgb)
    RGB = repmat(grayOrRgb, 1, 1, 3);
else
    RGB = grayOrRgb(:,:,1:3);
end

if ~isequal(size(mask, 1), size(RGB, 1)) || ~isequal(size(mask, 2), size(RGB, 2))
    mask = imresize(logical(mask), [size(RGB, 1), size(RGB, 2)], "nearest");
end

mask = logical(mask);
for channel = 1:3
    plane = RGB(:,:,channel);
    plane(mask) = (1 - alpha) .* plane(mask) + alpha .* color(channel);
    RGB(:,:,channel) = plane;
end

RGB = min(max(RGB, 0), 1);

end
