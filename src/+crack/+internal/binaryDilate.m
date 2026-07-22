function out = binaryDilate(BW, radius)
%binaryDilate Dilate a binary image using a square structuring element.

if nargin < 2 || radius <= 0
    out = logical(BW);
    return
end

se = true(2 * radius + 1);
out = conv2(double(BW), double(se), "same") > 0;

end
