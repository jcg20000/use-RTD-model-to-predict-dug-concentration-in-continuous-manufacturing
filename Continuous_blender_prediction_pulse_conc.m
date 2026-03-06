% 1. Parameters from our PFR + 2 CSTR fit
tau_p = 5.0; 
tau_s = 3.0;
t = 0:0.1:60; 
dt = t(2) - t(1);

% 2. The RTD Model E(t)
E = (t > tau_p) .* ((t - tau_p) / tau_s^2) .* exp(-(t - tau_p) / tau_s);

% 3. Define the Pulse Input Signal
% We inject a high concentration (100 mg/L) for a very short window (0.5 min)
C_in = zeros(size(t));
C_in(t >= 2 & t <= 2.5) = 100; 

% 4. Predict Effluent Concentration via Convolution
C_out = conv(C_in, E) * dt;
C_out = C_out(1:length(t)); % Match vector length

% 5. Visualization
figure;
subplot(2,1,1);
plot(t, C_in, 'b', 'LineWidth', 1.5);
ylabel('Inlet Conc (mg/L)'); title('Pulse Input (The "Injection")');
grid on;

subplot(2,1,2);
plot(t, C_out, 'r', 'LineWidth', 2);
ylabel('Outlet Conc (mg/L)'); title('Predicted Effluent (The "Response")');
xlabel('Time (min)');
grid on;