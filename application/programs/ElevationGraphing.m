%% Imports
% Bus Data
clear; close all; clc

function importCache(filename, variableName, fileExtension, refreshFiles)

arguments
    filename
    variableName
    fileExtension = ".xlsx"
    refreshFiles = false
end

scriptDir  = fileparts(mfilename('fullpath'));
dataFolder = fullfile(scriptDir, '..', 'data');

if ~isfolder(dataFolder)                  % catches the Temp\Editor_... path
    dataFolder = fullfile('..', 'data');
end

matFile  = fullfile(dataFolder, filename + ".mat");
xlsxFile = fullfile(dataFolder, filename + fileExtension);

if isfile(matFile) && ~refreshFiles
    data = load(matFile, variableName);
    assignin("base", variableName, data.(variableName))
else
    val = readtable(xlsxFile);
    assignin('base', variableName, val);

    S.(variableName) = val;
    save(matFile, '-struct', 'S');
end 
end

importCache("data_project_05", "data")

% dataSize = round(height(data) / minStop);
latitude = data.gps_0;
longitude = data.gps_1;

% Hightmap Data
% read the height map info
scriptDir = fileparts(mfilename('fullpath'));
heightFile = fullfile(scriptDir, '..', 'data', 'elevdata', "eindhoven_merged.tif");
[Z, R] = readgeoraster(heightFile, "OutputType", "single");

% convert heightmap info to a readable format for coordinates
Z(Z == -9999) = NaN;   
Z(Z == 0) = NaN;   
% there was an issue where 0 is not treated as like no data value and the
% plot looks ugly otherwise

%% Bus Hightmapping
function plot3DGraph(latitude,longitude,options)
% plot3D graph plots a graph with the GPS coordinates with height being z
% plotRoute3D(lat, lon, Height=h)  Height is the actual height
arguments
    latitude double
    longitude double
    options.Height double = []
    options.Units string {mustBeMember(options.Units, ["m","deg"])} = "m"
    % has to be either meters or degrees 
    options.Title string ="GPS route"
end

height = options.Height;

% make height info up if there's no supplied height data
if isempty(height) 
    t = linspace(0,1,numel(latitude))';
    height = 10 + 50*t;
end

isValid = ~isnan(latitude) & ~isnan(longitude) & ~isnan(height);
% remove values that are empty just in case 
latitude = latitude(isValid);
longitude = longitude(isValid);
height = height(isValid);

if options.Units == "m"
    mPerDeg = 111195; % metres per degree (great circle)
    x = (longitude - longitude(1)) * mPerDeg * cosd(latitude(1));     % east (m)
    y = (latitude  - latitude(1))  * mPerDeg;                         % north (m)
    xLabel = "East (m)";  yLabel = "North (m)";
else
    x = longitude;  y = latitude;
    xLabel = "Longitude (°)";  yLabel = "Latitude (°)";
end

figure

patch(x,y,height,height, 'FaceColor', 'none', 'EdgeColor', 'interp', 'LineWidth', 1)
hold off
grid on
xlabel(xLabel); ylabel(yLabel); zlabel("Height (m)")
cb = colorbar; cb.Label.String = "Height (m)";
title(options.Title)
view(3)
end

proj = projcrs(28992);
[xRD, yRD] = projfwd(proj, latitude, longitude);   

heightRoute = mapinterp(Z,R,xRD,yRD,"linear");

%% CLEAN DATA

%-----------------------------------------%
checkSize = 30 % window length in meters along the route (15 m on each side of a point)
d = [0; cumsum(sqrt(diff(xRD).^2 + diff(yRD).^2))];  
% cumulative distance driven (m)
%-----------------------------------------%

[d, keep] = unique(d, "stable"); 
% remove points where the bus stood still (duplicate distance);
% keep = indices of the points kept

heightKept = heightRoute(keep);
% keep only the same height values as the ones that were not removed so
% matrix size matches 

heightClean = filloutliers(heightKept, "linear", "movmedian", checkSize, "SamplePoints", d);
heightClean = fillmissing(heightClean, "linear", "SamplePoints", d);


%%  SLOPE CHECKING (AI GENERATED)

maxSlope = 0.10;

dU = (0:5:d(end))';                                   % even 5 m grid
hU = interp1(d, heightClean, dU);

bad = [abs(diff(hU) / 5) > maxSlope; false];     
bad = movmax(double(bad), 31) > 0; 

hU(bad) = NaN;
hU = fillmissing(hU, "linear", "SamplePoints", dU);
heightClean = interp1(dU, hU, d, "linear", "extrap");


%%

heightClean = smoothdata(heightClean, "gaussian", 50, "SamplePoints", d); %3rd argument is smoothing window


%% Eindhoven Heightmapping
function plotEindhoven(X, Y, Z)
    surf(X,Y,Z,EdgeColor="none")
    demcmap(Z)
end

[X,Y] = worldGrid(R);

%% Final Plotting

plot3DGraph(latitude(keep), longitude(keep), Units = "deg", Height = heightClean)
% plotEindhoven(X,Y,Z)

ax = gca; ax.ClippingStyle = "rectangle"; % makes it so terrain doesn't disappear when zooming in

% FIND COORDINATES OF POINT AT X METERS IN THE ROUTE
%[~, i] = min(abs(d - 350));             % d - meters in the route
% [latitude(keep(i)), longitude(keep(i))]  % paste output in google maps

% Units = "deg" or "m"

%% PLOT SMALL SEGMENT OF ROUTE IN 2D 
figure
plot(d, heightKept, "r")      % raw
hold on
plot(d, heightClean, "b")     % cleaned
hold off
legend("raw", "cleaned")
xlim([0 5000])
%%