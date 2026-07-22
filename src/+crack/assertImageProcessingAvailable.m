function assertImageProcessingAvailable()
%assertImageProcessingAvailable Require Image Processing Toolbox functions.

caps = crack.toolboxCapabilities();
if caps.ImageProcessingToolbox
    return
end

missing = strings(0, 1);
required = ["imgaussfilt", "adapthisteq", "edge", "bwmorph", "imbinarize", "bwareaopen"];
for k = 1:numel(required)
    if exist(required(k), "file") ~= 2
        missing(end + 1, 1) = required(k); %#ok<AGROW>
    end
end

message = "Image Processing Toolbox is required for the default project pipeline. " + ...
    "Missing functions: " + strjoin(missing, ", ") + ".";
error("crack:MissingImageProcessingToolbox", "%s", message);

end
