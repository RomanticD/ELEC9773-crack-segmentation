function labelIDs = pixelLabelIDs(datasetName)
%pixelLabelIDs Return pixel values for background and crack labels.

switch lower(string(datasetName))
    case "cfd"
        labelIDs = [0 1];
    case "deepcrack"
        labelIDs = [0 255];
    case "crack500"
        labelIDs = [0 1];
    otherwise
        labelIDs = [0 1];
end

end
