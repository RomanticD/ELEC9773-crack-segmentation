function out = binaryOpen(BW, radius)
%binaryOpen Open a binary image.

out = crack.internal.binaryDilate(crack.internal.binaryErode(BW, radius), radius);

end
