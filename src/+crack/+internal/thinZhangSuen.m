function skel = thinZhangSuen(BW, maxIterations)
%thinZhangSuen Skeletonize a binary image using Zhang-Suen thinning.

if nargin < 2 || isempty(maxIterations)
    maxIterations = 160;
end

skel = logical(BW);
if ~any(skel(:))
    return
end

for iteration = 1:maxIterations
    previous = skel;
    skel = thinningSubIteration(skel, 1);
    skel = thinningSubIteration(skel, 2);
    if isequal(previous, skel)
        break
    end
end

end

function BW = thinningSubIteration(BW, phase)
P = false(size(BW) + 2);
P(2:end-1, 2:end-1) = BW;

P1 = P(2:end-1, 2:end-1);
P2 = P(1:end-2, 2:end-1);
P3 = P(1:end-2, 3:end);
P4 = P(2:end-1, 3:end);
P5 = P(3:end, 3:end);
P6 = P(3:end, 2:end-1);
P7 = P(3:end, 1:end-2);
P8 = P(2:end-1, 1:end-2);
P9 = P(1:end-2, 1:end-2);

neighbors = double(P2) + double(P3) + double(P4) + double(P5) + ...
    double(P6) + double(P7) + double(P8) + double(P9);
transitions = double(~P2 & P3) + double(~P3 & P4) + double(~P4 & P5) + ...
    double(~P5 & P6) + double(~P6 & P7) + double(~P7 & P8) + ...
    double(~P8 & P9) + double(~P9 & P2);

if phase == 1
    marker = P1 & neighbors >= 2 & neighbors <= 6 & transitions == 1 & ...
        ~(P2 & P4 & P6) & ~(P4 & P6 & P8);
else
    marker = P1 & neighbors >= 2 & neighbors <= 6 & transitions == 1 & ...
        ~(P2 & P4 & P8) & ~(P2 & P6 & P8);
end

BW(marker) = false;

end
