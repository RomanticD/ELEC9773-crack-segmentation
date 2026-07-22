%runApp Launch the crack segmentation comparison app.

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(projectRoot, "src")));
addpath(fullfile(projectRoot, "apps"));

CrackSegmentationApp;
