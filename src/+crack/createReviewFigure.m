function createReviewFigure(I, groundTruth, result, outputPath, titleText)
%createReviewFigure Save a four-panel visual summary for one sample.

if nargin < 5
    titleText = "Classical segmentation review";
end

fig = figure("Visible", "off", "Color", "w", "Position", [100 100 1200 800]);
layout = tiledlayout(fig, 2, 3, "Padding", "compact", "TileSpacing", "compact");
layout.OuterPosition = [0 0 1 0.94];
annotation(fig, "textbox", [0 0.955 1 0.04], ...
    String=titleText, EdgeColor="none", HorizontalAlignment="center", ...
    FontWeight="bold", FontSize=14, Interpreter="none");

nexttile;
imshow(I);
title("Input");

nexttile;
imshow(result.Preprocessed, []);
title("Preprocessed");

nexttile;
if isempty(groundTruth)
    axis off
    text(0.5, 0.5, "No ground truth", ...
        HorizontalAlignment="center", FontWeight="bold");
else
    imshow(groundTruth);
end
title("Ground truth");

nexttile;
imshow(result.Mask);
title("Predicted mask");

nexttile;
imshow(result.PrunedSkeleton);
title("Skeleton");

nexttile;
imshow(crack.overlayMask(I, result.Mask, [1 0 0], 0.45));
title("Overlay");

outputFolder = fileparts(outputPath);
if ~isfolder(outputFolder)
    mkdir(outputFolder);
end
exportgraphics(fig, outputPath, "Resolution", 160);
close(fig);

end
