% =========================================================================
% Demo Script: 13C-to-1H Polarization Transfer Analysis
% =========================================================================
clear; clc; close all;

%% 1. DEFINE EXPERIMENTAL PARAMETERS
FA_deg = 10.0;       % Flip angle applied to both nuclei
TR_sec = 3.0;        % Repetition time in seconds
T1_water_sec = 2.908;% Intrinsic T1 of water protons at 3T

%% 2. LOAD EXTRACTED DATA
% Define the relative path to the data folder
data_dir = 'Sample_data';
filename = 'H2O_pH_1.63.mat';
file_path = fullfile(data_dir, filename);

fprintf('Loading data from: %s\n', file_path);
load(file_path); 

%% 3. RUN THE KINETIC MODEL
fprintf('Running two-pool kinetic fit...\n');
results = fit_polarization_transfer(S_13C, S_1H, FA_deg, TR_sec, T1_water_sec);

fprintf('--- FIT RESULTS ---\n');
fprintf('Polarization Transfer Rate (k): %.4f s^-1\n', results.k_transfer_rate);
fprintf('Water Apparent T1:              %.3f s\n', results.T1_apparent_1H);
fprintf('-------------------\n');

%% 4. VISUALIZE (PUBLICATION STYLE)
time_axis = (0:length(S_1H)-1)' * TR_sec;

% Initialize figure with specific dimensions for consistent scaling
hFig = figure('Name', 'Polarization Transfer Fit', 'Color', 'w', 'Position', [100, 100, 900, 600]);

% Plot data and fit with adjusted marker and line sizes
plot(time_axis, S_1H, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 6, 'DisplayName', 'Measured ^1H Data');
hold on;
plot(time_axis, results.fitted_curve, 'b-', 'LineWidth', 2.0, 'DisplayName', 'Kinetic Fit');
hold off;

% Publication formatting for labels and title
xlabel('Time (s)', 'FontSize', 14, 'FontWeight', 'bold', 'FontName', 'Arial');
ylabel('Signal Intensity (a.u.)', 'FontSize', 14, 'FontWeight', 'bold', 'FontName', 'Arial');
title('^{13}C to ^1H Polarization Transfer Fit', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Arial');

% Clean axes styling
set(gca, 'FontSize', 14, ...
         'FontName', 'Arial', ...
         'LineWidth', 1.5, ...
         'Box', 'off', ...
         'TickDir', 'out');

% Format legend
legend('Box', 'off', 'Location', 'best', 'FontSize', 12);

% Optional: Export to high-resolution SVG
% print(hFig, 'Figure_Kinetic_Fit_Demo.svg', '-dsvg', '-r600');