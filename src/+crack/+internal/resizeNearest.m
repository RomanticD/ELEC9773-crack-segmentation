function out = resizeNearest(in, targetSize)
%resizeNearest Resize 2-D arrays using nearest-neighbor sampling.

targetSize = double(targetSize(1:2));
[rows, cols] = size(in);
if rows == targetSize(1) && cols == targetSize(2)
    out = in;
    return
end

rowIdx = max(1, min(rows, round(linspace(1, rows, targetSize(1)))));
colIdx = max(1, min(cols, round(linspace(1, cols, targetSize(2)))));
out = in(rowIdx, colIdx);

end
