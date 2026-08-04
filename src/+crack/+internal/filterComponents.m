function cleaned = filterComponents(BW, minArea, minMajorAxisLength)
%filterComponents Filter 8-connected components by area and major axis.

BW = logical(BW);
minArea = max(1, double(minArea));
minMajorAxisLength = max(0, double(minMajorAxisLength));
if ~any(BW(:))
    cleaned = BW;
    return
end

[rowCount, columnCount] = size(BW);
foregroundCount = nnz(BW);
visited = false(rowCount, columnCount);
cleaned = false(rowCount, columnCount);
queue = zeros(foregroundCount, 1);
component = zeros(foregroundCount, 1);
foreground = find(BW);

for foregroundIndex = 1:foregroundCount
    startIndex = foreground(foregroundIndex);
    if visited(startIndex)
        continue
    end

    head = 1;
    tail = 1;
    count = 0;
    sumRows = 0;
    sumColumns = 0;
    sumRowsSquared = 0;
    sumColumnsSquared = 0;
    sumRowColumn = 0;
    queue(1) = startIndex;
    visited(startIndex) = true;

    while head <= tail
        pixelIndex = queue(head);
        head = head + 1;
        count = count + 1;
        component(count) = pixelIndex;
        [row, column] = ind2sub([rowCount columnCount], pixelIndex);
        sumRows = sumRows + row;
        sumColumns = sumColumns + column;
        sumRowsSquared = sumRowsSquared + row * row;
        sumColumnsSquared = sumColumnsSquared + column * column;
        sumRowColumn = sumRowColumn + row * column;

        firstRow = max(1, row - 1);
        lastRow = min(rowCount, row + 1);
        firstColumn = max(1, column - 1);
        lastColumn = min(columnCount, column + 1);
        for neighborRow = firstRow:lastRow
            for neighborColumn = firstColumn:lastColumn
                neighborIndex = sub2ind([rowCount columnCount], ...
                    neighborRow, neighborColumn);
                if BW(neighborIndex) && ~visited(neighborIndex)
                    tail = tail + 1;
                    queue(tail) = neighborIndex;
                    visited(neighborIndex) = true;
                end
            end
        end
    end

    meanRow = sumRows / count;
    meanColumn = sumColumns / count;
    rowMoment = sumRowsSquared / count - meanRow * meanRow + 1 / 12;
    columnMoment = sumColumnsSquared / count - ...
        meanColumn * meanColumn + 1 / 12;
    crossMoment = sumRowColumn / count - meanRow * meanColumn;
    momentDifference = rowMoment - columnMoment;
    majorAxisLength = 2 * sqrt(2) * sqrt(max(0, ...
        rowMoment + columnMoment + ...
        sqrt(momentDifference * momentDifference + 4 * crossMoment * crossMoment)));

    if count >= minArea && majorAxisLength >= minMajorAxisLength
        cleaned(component(1:count)) = true;
    end
end

end
