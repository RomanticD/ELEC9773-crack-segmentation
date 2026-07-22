function root = projectRoot()
%projectRoot Return the absolute folder that contains this MATLAB project.

thisFile = mfilename("fullpath");
packageFolder = fileparts(thisFile);
sourceFolder = fileparts(packageFolder);
root = fileparts(sourceFolder);

end
