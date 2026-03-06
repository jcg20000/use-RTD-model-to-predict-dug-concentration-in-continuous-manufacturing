% 1. Use the fitted parameters from before
tau_p = 5.0; 
tau_s = 3.0;
t = 0:0.1:60; % Time vector
dt = t(2) - t(1);

% 2. Define the RTD model E(t)
E = (t > tau_p) .* ((t - tau_p) / tau_s^2) .* exp(-(t - tau_p) / tau_s);

% 3. Define the Input Signal (e.g., a Step Input of 10 mg/L)
C_in = zeros(size(t));
C_in(t >= 5) = 10; % Input concentration jumps to 10 at t=5

% 4. Predict Effluent Concentration via Convolution
% Note: multiply by dt to account for the integral discretization
C_out = conv(C_in, E) * dt;

% 5. Trim C_out to match original time vector length
C_out = C_out(1:length(t));

% 6. Plotting the results
figure;
plot(t, C_in, 'b--', 'LineWidth', 1.5, 'DisplayName', 'Inlet Concentration (C_{in})'); hold on;
plot(t, C_out, 'r-', 'LineWidth', 2, 'DisplayName', 'Predicted Effluent (C_{out})');
grid on; xlabel('Time (min)'); ylabel('Concentration (mg/L)');
title('Predicting Reactor Response to Step Change');
legend;