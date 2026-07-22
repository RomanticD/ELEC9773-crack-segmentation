function P = padReplicate(I, padRows, padCols)
%padReplicate Pad a 2-D array by repeating border values.

if padRows == 0 && padCols == 0
    P = I;
    return
end

[rows, cols] = size(I);
rowIdx = [ones(1, padRows), 1:rows, rows .* ones(1, padRows)];
colIdx = [ones(1, padCols), 1:cols, cols .* ones(1, padCols)];
P = I(rowIdx, colIdx);

end
