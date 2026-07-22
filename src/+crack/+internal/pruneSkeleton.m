function pruned = pruneSkeleton(skel, iterations)
%pruneSkeleton Remove short endpoint branches from a skeleton.

pruned = logical(skel);
if nargin < 2 || iterations <= 0
    return
end

kernel = ones(3);
for k = 1:iterations
    neighbors = conv2(double(pruned), kernel, "same") - double(pruned);
    endpoints = pruned & neighbors <= 1;
    if ~any(endpoints(:))
        break
    end
    pruned(endpoints) = false;
end

end
