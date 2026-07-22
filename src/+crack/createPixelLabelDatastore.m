function pxds = createPixelLabelDatastore(samples, datasetName, classNames)
%createPixelLabelDatastore Create a pixelLabelDatastore for known mask IDs.

if nargin < 2 || isempty(datasetName)
    datasetName = samples.Dataset(1);
end
if nargin < 3 || isempty(classNames)
    classNames = ["background", "crack"];
end

labelIDs = crack.pixelLabelIDs(datasetName);
maskFiles = cellstr(samples.MaskPath(:)');
pxds = pixelLabelDatastore(maskFiles, cellstr(classNames), labelIDs);

end
