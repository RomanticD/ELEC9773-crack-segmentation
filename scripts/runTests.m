%runTests Run the MATLAB unit test suite for the project.

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(fullfile(projectRoot, "src")));

results = runtests(fullfile(projectRoot, "tests"), IncludeSubfolders=true);
disp(table(results));
assertSuccess(results);
