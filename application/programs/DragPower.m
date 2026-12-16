clear; close all; clc

%% 

airDensity = 1.225;


%% Spec imports
importCache("data_project_05", "data");
importCache('busspecs', "busspecs");

busLength = busspecs.value(1);

%% Data imports

importCache("data_project_05", "data");

windSpeed = data.Wind_speed;
windDir = deg2rad(data.Wind_direction_to_bus);
busSpeed = data.WheelBasedVehicleSpeed;

%% 

function dragPowerPerCd = getDragPower(v, windDir, width, height, rho)
arguments
    v
    windDir
    width = 2.55
    height = 3.29
    rho = 1.225
end

vWindAlong = windSpeed .* cos(windDir);
A = width * height;
relativeSpeed2 = (v - vWindAlong).^2;
dragPowerPerCd = 0.5 * rho * A .* relativeSpeed2 .* v;
end

dragPower = getDragPower(busSpeed, windAlong, busWidth, busHeight);
