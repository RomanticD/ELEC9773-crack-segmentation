function out = binaryErode(BW, radius)
%binaryErode Erode a binary image using a square structuring element.

if nargin < 2 || radius <= 0
    out = logical(BW);
    return
end

se = true(2 * radius + 1);
out = conv2(double(BW), double(se), "same") >= nnz(se);

end
