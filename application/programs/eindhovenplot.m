scriptDir = fileparts(mfilename('fullpath'));
heightFile = fullfile(scriptDir, '..', 'data', 'elevdata', "eindhoven_merged.tif");
[Z,R] = readgeoraster(heightFile, "OutputType", "single");
p = R.ProjectedCRS;
[x,y] = worldGrid(R);
[lat,lon] = projinv(p,x,y);

figure
geoshow(lat,lon)
mapshow(x, y, Z)