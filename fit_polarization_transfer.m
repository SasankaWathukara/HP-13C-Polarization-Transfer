function fit_results = fit_polarization_transfer(S_13C, S_1H, FA_deg, TR_sec, T1_water_sec)
% FIT_POLARIZATION_TRANSFER Performs two-pool kinetic modeling of 13C-to-1H transfer.

% INPUTS:
%   S_13C        - 1D array of measured 13C peak intensities
%   S_1H         - 1D array of measured 1H peak intensities (must match S_13C length)
%   FA_deg       - Flip angle in degrees (e.g., 10)
%   TR_sec       - Repetition time in seconds (e.g., 3.0)
%   T1_water_sec - Intrinsic T1 of water protons at given field strength (e.g., 2.908)
%
% OUTPUTS:
%   fit_results  - Struct containing fitted transfer rate (k), apparent T1, 
%                  baseline, and the simulated fitted curve for plotting.

    % 1.Validation of Input
    if length(S_13C) ~= length(S_1H)
        error('Input arrays S_13C and S_1H must be the same length.');
    end
    
    % Check column vectors
    S_13C = S_13C(:);
    S_1H = S_1H(:);

    % 2. Setup Kinetic Fit
    % p(1) = Transfer Rate (k)
    % p(2) = Baseline offset (C)
    % p(3) = Initial Water Magnetization (Mz_init)
    
    % Dynamic initial guesses based on the provided data
    guess_k = 0.1;
    guess_C = mean(S_1H(end-5:end)); % Estimate baseline from tail
    guess_Mz_init = S_1H(1) / sind(FA_deg);
    
    p_initial = [guess_k, guess_C, guess_Mz_init];
    lower_bounds = [0, 0, 0];
    
    % Define the objective function for lsqcurvefit
    % We pass the 13C data into the simulation as the driving function
    fit_function = @(p, x_dummy) simulate_exchange(p, S_13C, FA_deg, TR_sec, T1_water_sec);
    
    % 3. Execute Non-Linear Optimization
    options = optimoptions('lsqcurvefit', 'Display', 'off');
    [p_optimal, resnorm] = lsqcurvefit(fit_function, p_initial, ...
                                       zeros(size(S_1H)), S_1H, lower_bounds, [], options);
    
    % 4. Extract and Calculate Metrics
    k_rate = p_optimal(1);
    C_base = p_optimal(2);
    
    % Calculate Apparent T1 (Eq 4 from manuscript: 1/T1_int = 1/T1_app + k)
    R1_app = (1 / T1_water_sec) + k_rate;
    T1_1H_app = 1 / R1_app;
    
    % 5. Package Output
    fit_results.k_transfer_rate = k_rate;
    fit_results.T1_apparent_1H  = T1_1H_app;
    fit_results.baseline        = C_base;
    fit_results.initial_Mz      = p_optimal(3);
    fit_results.resnorm         = resnorm;
    fit_results.fitted_curve    = fit_function(p_optimal, []);
end

% =========================================================================
% LOCAL FUNCTION: The Discrete Two-Pool Exchange Model
% =========================================================================
function S_water_sim = simulate_exchange(p, S_13C_decay, FA_deg, TR_sec, T1_water_sec)
    k_rate   = p(1);
    C_base   = p(2);
    Mz_water = p(3); % Initial state
    
    FA_rad = deg2rad(FA_deg);
    n_pts  = length(S_13C_decay);
    S_water_dynamic = zeros(n_pts, 1);
    
    % Iterative simulation of magnetization evolution and RF depletion
    for n = 1:n_pts-1
        S_water_dynamic(n) = Mz_water * sin(FA_rad);
        
        % 1H Relaxation over TR
        Mz_water = Mz_water * cos(FA_rad) * exp(-TR_sec / T1_water_sec);
        
        % Magnetization transfer from 13C pool over TR
        transfer_gain = k_rate * S_13C_decay(n) * TR_sec;
        Mz_water = Mz_water + transfer_gain;
    end
    % Final point
    S_water_dynamic(n_pts) = Mz_water * sin(FA_rad);
    
    S_water_sim = S_water_dynamic + C_base;
end