function out = binaryClose(BW, radius)
%binaryClose Close a binary image.

out = crack.internal.binaryErode(crack.internal.binaryDilate(BW, radius), radius);

end
