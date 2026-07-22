function J = gaussianSmooth(I, sigma)
%gaussianSmooth Smooth a 2-D image using a separable Gaussian kernel.

I = double(I);
if nargin < 2 || sigma <= 0
    J = I;
    return
end

radius = max(1, ceil(3 * sigma));
x = -radius:radius;
kernel = exp(-(x.^2) ./ (2 * sigma^2));
kernel = kernel ./ sum(kernel);

P = crack.internal.padReplicate(I, radius, radius);
J = conv2(conv2(P, kernel, "same"), kernel', "same");
J = J(radius + 1:end - radius, radius + 1:end - radius);

end
