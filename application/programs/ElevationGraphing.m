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

% meters > row/col in Z
[row, col] = worldToDiscrete(R, xRD, yRD);

% row/col > one height per GPS point
inside = ~isnan(row) & ~isnan(col);
heightRoute = NaN(size(row));           % default: no height
heightRoute(inside) = Z(sub2ind(size(Z), row(inside), col(inside)));

% I think there's a better way to do this I'll check later

%% Eindhoven Hightmapping
function plotEindhoven(X, Y, Z)
    surf(X,Y,Z,EdgeColor="none")
    demcmap(Z)
end

[X,Y] = worldGrid(R);


%% Final Plotting

plot3DGraph(data.gps_0, data.gps_1, Units = "deg", Height = heightRoute)
%plotEindhoven(X,Y,Z)

% Units = "deg" or "m"
