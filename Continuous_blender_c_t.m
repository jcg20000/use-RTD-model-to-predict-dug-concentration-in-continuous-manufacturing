%% 1. Simulated Raw Effluent Data (Concentration vs Time)
t_data = 0:1:30; % minutes
tau_p_act = 5.0; % Actual PFR time
tau_s_act = 3.0; % Actual CSTR time (per CSTR)
M_tracer = 100;  % Total mass of tracer injected

% Generating simulated concentration with noise
C_true = (t_data > tau_p_act) .* (M_tracer * (t_data - tau_p_act) / tau_s_act^2) .* ...
         exp(-(t_data - tau_p_act) / tau_s_act);
C_exp = C_true + 0.5 * randn(size(t_data)); 
C_exp(C_exp < 0) = 0; % Concentrations can't be negative

%% 2. Normalize Data to get E(t)
% Use trapezoidal integration to find the area under the C(t) curve
area_C = trapz(t_data, C_exp);
E_exp = C_exp / area_C;

%% 3. Define the PFR + 2 CSTR Model
% x(1) = tau_p (PFR time), x(2) = tau_s (Individual CSTR time)
rtd_model = @(x, t) (t > x(1)) .* ((t - x(1)) / x(2)^2) .* exp(-(t - x(1)) / x(2));

%% 4. Perform the Non-linear Fit
x0 = [2, 2];      % Initial guess [tau_p, tau_s]
lb = [0, 0.5];    % Lower bounds (can't have 0 volume CSTR for this math)
ub = [15, 10];    % Upper bounds

[x_fit, resnorm] = lsqcurvefit(rtd_model, x0, t_data, E_exp, lb, ub);

%% 5. Results and Plotting
tau_total = x_fit(1) + 2*x_fit(2);
fprintf('Optimized PFR Time (tau_p): %.2f min\n', x_fit(1));
fprintf('Optimized CSTR Time (tau_s): %.2f min (per tank)\n', x_fit(2));
fprintf('Total Mean Residence Time: %.2f min\n', tau_total);

figure;
plot(t_data, E_exp, 'ko', 'MarkerFaceColor', 'k', 'DisplayName', 'Normalized Exp Data'); hold on;
t_fine = linspace(0, 30, 200); % Smooth line for plotting
plot(t_fine, rtd_model(x_fit, t_fine), 'r-', 'LineWidth', 2, 'DisplayName', 'PFR + 2 CSTR Fit');
xlabel('Time (min)'); ylabel('E(t) (min^{-1})');
title('RTD Model Fitting: Effluent Analysis');
legend; grid on;
%%
figure;
plot(t_data, C_exp, 'ko', 'MarkerFaceColor', 'k', 'DisplayName', 'Exp Data');
xlabel('Time (min)'); ylabel('C(t) mg/mL');