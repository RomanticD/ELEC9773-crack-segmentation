function caps = toolboxCapabilities()
%toolboxCapabilities Report optional MathWorks toolbox functionality.

caps = struct();
caps.ImageProcessingToolbox = hasFunction("imgaussfilt") && ...
    hasFunction("adapthisteq") && hasFunction("edge") && hasFunction("bwmorph");
caps.DeepLearningToolbox = hasFunction("trainnet") || hasFunction("trainNetwork");
caps.ComputerVisionToolbox = hasFunction("vision.ForegroundDetector") || ...
    hasFunction("insertShape");
caps.StatisticsToolbox = hasFunction("cvpartition") || hasFunction("perfcurve");

caps.HasImgaussfilt = hasFunction("imgaussfilt");
caps.HasAdapthisteq = hasFunction("adapthisteq");
caps.HasEdge = hasFunction("edge");
caps.HasBwmorph = hasFunction("bwmorph");
caps.HasImbinarize = hasFunction("imbinarize");
caps.HasBwareaopen = hasFunction("bwareaopen");
caps.HasUnetLayers = hasFunction("unetLayers");
caps.HasPixelLabelDatastore = hasFunction("pixelLabelDatastore");

end

function tf = hasFunction(name)
tf = exist(name, "file") == 2 || exist(name, "class") == 8 || exist(name, "builtin") == 5;
end
