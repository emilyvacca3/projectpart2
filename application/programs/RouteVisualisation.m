clear all; close all; clc

disp(pwd)

%% Settings
gendetailedmap = true % do not set to true. Your pc will run forever.
zeroSpeed = 0.01;
minStop = 5; % how many seconds a bus should not be moving in order to count as a stop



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
dataSize = round(height(data) / minStop);
latitude = data.gps_0;
longitude = data.gps_1;
speed = data.WheelBasedVehicleSpeed; % speed in m/s
totalDist = data.HighResolutionTotalVehicleDistance; % distance in m (?)
isStopped = abs(speed) < zeroSpeed; % change based on error of speed 
% this gives a list of all rows that either are false or true based on
% whether it matches the speed cutoff

importCache("busstopssimple", "stops");
stopLatitude = stops.stop_lat;
stopLongitude = stops.stop_lon;

importCache('busspecs', "busspecs");
buslength = busspecs.value(1);

count = 0;
stopLat = zeros(dataSize);
stopLon = zeros(dataSize);
stopDistances = zeros(dataSize);
maxStopDistance = 0;
stopDistance = 0;

%I want to check which bus stops the bus runs by. 
% I saw that the bus does not stop at every bus stop. 
% Do we do this per stopped bus stop + manual?

stopCount = 0;
for i = 1:numel(isStopped)
    if isStopped(i)
        count = count + 1; % if it's true (speed is low enough), increase seconds being still by 1
    else
        if count>= minStop
            stopCount = stopCount + 1;
            idx = (i-count):(i-1); % rows of the run that ended
            stopLat(stopCount) = mean(latitude(idx)); % just take the average from that range while it was stopped
            stopLon(stopCount) = mean(longitude(idx));
            if stopCount > 1
                stopDistances(stopCount) = deg2km(distance(stopLat(stopCount), stopLon(stopCount), stopLat(stopCount-1), stopLon(stopCount-1)), "earth");
            else
                stopDistances(1) = 0.1;
            end
        end
    count = 0;
    end
end

stopLat = nonzeros(stopLat);
stopLon = nonzeros(stopLon);
stopDistances = nonzeros(stopDistances);

n = length(stopLat);

halfStopLat = interp1(1:n,stopLat,1:0.25:n);
halfStopLon = interp1(1:n,stopLon,1:0.25:n);

onRouteStopsLat = zeros(length(stopLatitude));
onRouteStopsLon = zeros(length(stopLatitude));
stopCount = 0;

if gendetailedmap
    for i = 1:numel(stopLatitude)
        for j = 1:numel(halfStopLat)
            if deg2km(distance(stopLatitude(i), stopLongitude(i), halfStopLat(j), halfStopLon(j)), "earth") < 0.13 * stopDistances(ceil(j/4))
                stopCount = stopCount + 1;
                onRouteStopsLat(stopCount) = stopLatitude(i);
                onRouteStopsLon(stopCount) = stopLongitude(i);
                break
            end
        end
    end
end

onRouteStopsLat = nonzeros(onRouteStopsLat);
onRouteStopsLon = nonzeros(onRouteStopsLon);

% ARROW PARAMS

arrowLocations = [];
arrowStep = 100; % how often do we plot arrows
arrowLocations = 1:arrowStep:height(data)-1;

%%% 

% PLOT ARROW

function plot_arrow_geoplot(begin_point,end_point,varargin) % source: [1] 

if ~(isvector(begin_point) && length(begin_point)==2)
    error('begin_point is not a 2D vector') 
end

if ~(isvector(end_point) && length(end_point)==2)
    error('end_point is not a 2D vector') 
end

begin_point = begin_point(:)';
end_point = end_point(:)';

pivot_x = end_point(1);
pivot_y = end_point(2);

theta = 20;

px = begin_point(1);
py = begin_point(2);

s = sind(theta);
c = cosd(theta);

px = (px - pivot_x)*0.4;
py = (py - pivot_y)*0.4;

xnew = px * c - py * s;
ynew = px * s + py * c;

px = xnew + pivot_x;
py = ynew + pivot_y;

theta = -20;

px2 = begin_point(1);
py2 = begin_point(2);

s = sind(theta);
c = cosd(theta);

px2 = (px2 - pivot_x)*0.4;
py2 = (py2 - pivot_y)*0.4;

xnew = px2 * c - py2 * s;
ynew = px2 * s + py2 * c;

px2 = xnew + pivot_x;
py2 = ynew + pivot_y;

% plot
geoplot([begin_point(1) end_point(1)],[begin_point(2) end_point(2)],... % line
    [px end_point(1)],[py end_point(2)],... % arrow end first part
    [px2 end_point(1)],[py2 end_point(2)],varargin{:}) % arrow end second part

end

% -------

% init map

geoplot(latitude,longitude,"k-","LineWidth",2,"DisplayName","Bus route")
hold on 

%


% PLOT ROUTE DIRECTION %
tLength = 20;
arrowLenM= 50; % length of arrows in meters
minMoveM = 20; % minimum move distance to be counted as an arrow in meters

arrowLen = arrowLenM/111000;
minMove = minMoveM/111000;

k = arrowLocations(arrowLocations + tLength <= height(data));
lenM = hypot(latitude(k+tLength)-latitude(k), ...
    (longitude(k+tLength)-longitude(k)).*cosd(latitude(k))) * 111000;
disp(sort(lenM)')

for k = arrowLocations
    if k + tLength > height(data) % if out of bounds
        break
    end
    a = [latitude(k) longitude(k)];
    b = [latitude(k+tLength) longitude(k+tLength)];
    d = b - a; % distance
    if norm(d) < minMove % if around the non moving threshold
        continue
    end

    b = a + arrowLen * d / norm(d); 

    % d*norm(d) gives a scaled distance to be consistent
    % so if a bus was fast or slow in that timestamp it's still the same
    % length


    plot_arrow_geoplot(a,b,'Color','r','LineWidth',2,'HandleVisibility', 'off') 

    %m = (a + b)/2;   % midpoint
    %geoplot([a(1) m(1)], [a(2) m(2)], 'r-', 'LineWidth', 2, 'HandleVisibility', 'off') % red = start
    %geoplot([m(1) b(1)], [m(2) b(2)], 'b-', 'LineWidth', 2, 'HandleVisibility', 'off') % blue = end

    % handlevisibility off does not display them inside the legend and
    % actually plots all arrows
end
% ------------ %

geoscatter(stopLat,stopLon,"filled","blue")
if gendetailedmap
    geoscatter(onRouteStopsLat,onRouteStopsLon,"*","green")
end

geobasemap streets
title("My data points")
legend
