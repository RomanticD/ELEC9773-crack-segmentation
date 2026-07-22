function Y = normalize01(X)
%normalize01 Scale numeric data to [0, 1] while handling constant arrays.

X = double(X);
if isempty(X)
    Y = X;
    return
end

lo = min(X(:));
hi = max(X(:));
range = hi - lo;

if range <= eps(max(abs([lo hi 1])))
    Y = zeros(size(X));
else
    Y = (X - lo) ./ range;
end

Y = min(max(Y, 0), 1);

end
