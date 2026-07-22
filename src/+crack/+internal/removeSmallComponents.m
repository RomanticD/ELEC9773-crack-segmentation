function cleaned = removeSmallComponents(BW, minArea)
%removeSmallComponents Remove 8-connected components smaller than minArea.

BW = logical(BW);
if nargin < 2 || minArea <= 1 || ~any(BW(:))
    cleaned = BW;
    return
end

[rows, cols] = size(BW);
visited = false(rows, cols);
cleaned = false(rows, cols);
foreground = find(BW);

for n = 1:numel(foreground)
    startIdx = foreground(n);
    if visited(startIdx)
        continue
    end

    queue = zeros(numel(foreground), 1);
    component = zeros(numel(foreground), 1);
    head = 1;
    tail = 1;
    count = 0;
    queue(tail) = startIdx;
    visited(startIdx) = true;

    while head <= tail
        idx = queue(head);
        head = head + 1;
        count = count + 1;
        component(count) = idx;
        [r, c] = ind2sub([rows cols], idx);

        r1 = max(1, r - 1);
        r2 = min(rows, r + 1);
        c1 = max(1, c - 1);
        c2 = min(cols, c + 1);

        for rr = r1:r2
            for cc = c1:c2
                nextIdx = sub2ind([rows cols], rr, cc);
                if BW(nextIdx) && ~visited(nextIdx)
                    tail = tail + 1;
                    queue(tail) = nextIdx;
                    visited(nextIdx) = true;
                end
            end
        end
    end

    if count >= minArea
        cleaned(component(1:count)) = true;
    end
end

end
