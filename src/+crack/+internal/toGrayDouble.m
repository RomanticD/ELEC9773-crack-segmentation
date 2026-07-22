function gray = toGrayDouble(I)
%toGrayDouble Convert an image array to grayscale double in [0, 1].

if islogical(I)
    X = double(I);
elseif isa(I, "uint8")
    X = double(I) ./ 255;
elseif isa(I, "uint16")
    X = double(I) ./ 65535;
elseif isa(I, "uint32")
    X = double(I) ./ double(intmax("uint32"));
else
    X = double(I);
    if ~isempty(X)
        maxValue = max(X(:));
        minValue = min(X(:));
        if maxValue > 1 || minValue < 0
            X = crack.internal.normalize01(X);
        end
    end
end

if ndims(X) == 3
    gray = 0.2989360213 .* X(:,:,1) + 0.5870430745 .* X(:,:,2) + ...
        0.1140209043 .* X(:,:,3);
else
    gray = X;
end

gray = min(max(gray, 0), 1);

end
