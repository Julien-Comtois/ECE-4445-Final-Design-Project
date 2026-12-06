clc, clearvars, close all;

% File Inputs
filename  = 'Closed_Test1.dat';
fs_search = [20 500]; % Smaller window where the main resonance peak lives for computation

% Loading the data and converting dBZ to Z
data = readmatrix(filename, 'NumHeaderLines', 1); % Skips the header row
f = data(:,1); % Frequency (Hz)
mag_dB = data(:,2); % Impedance magnitude (dBZ)
phase_deg = data(:,3); % Phase (degrees)
Zmag = 10.^(mag_dB/20); % dB ohms -> linear ohms
Z = Zmag .* exp(1j*deg2rad(phase_deg)); % complex Z (needed for Z_LE)

% Finding f_s and the resonance peak (does not depend on R_E)
idx = find(f >= fs_search(1) & f <= fs_search(2)); % only looking inside the smaller window we created
[Zpeak, k] = max(Zmag(idx)); % resonance peak = R_E + R_ES
k = idx(k); % corresponding index in the full data set to then locate fs
fs = f(k); % resonance frequency

% Iteratively solving for R_E
% Start with the first data point, compute everything, then use the model to
% remove the small motional part from the first point to get a better R_E.
% Repeat until R_E stops changing.

RE = Zmag(1); % starting guess
for iter = 1:50
    RES = Zpeak - RE; % R_ES
    R1 = sqrt(RE*(RE + RES)); % geometric mean of RE and peak
    % Finding f1 and f2 (straight-line estimate between the points on either side of R1)
    kL = find(Zmag(1:k) < R1, 1, 'last');
    f1 = interp1(Zmag(kL:kL+1), f(kL:kL+1), R1);
    kU = k - 1 + find(Zmag(k:end) < R1, 1, 'first');
    f2 = interp1(Zmag(kU-1:kU), f(kU-1:kU), R1);
    % Calculating the quality factors
    QMS = fs/(f2 - f1) * sqrt((RE + RES)/RE);
    QES = QMS * RE/RES;
    QTS = QES*QMS / (QES+QMS);
    % Motional impedance at the first frequency, then updating R_E
    x = f(1)/fs;
    Zmot1 = RES * (1j*x/QMS) / (1 - x^2 + 1j*x/QMS);
    RE_new = real(Z(1)) - real(Zmot1); % removing the motional part from the real part of the first point
    if abs(RE_new - RE) < 1e-6 % converged
        break
    end
    RE = RE_new;
end

% Printing the results
fprintf('Iterations = %d\n', iter);
fprintf('RE = %.3f ohm (iterated, started from first data point = %.3f ohm)\n', RE, Zmag(1));
fprintf('fs = %.2f Hz\n', fs);
fprintf('Peak = %.3f ohm (RE + RES)\n', Zpeak);
fprintf('RES = %.3f ohm\n', RES);
fprintf('R1 = %.3f ohm\n', R1);
fprintf('f1 = %.2f Hz,  f2 = %.2f Hz\n', f1, f2);
fprintf('QMS = %.3f\n', QMS);
fprintf('QES = %.3f\n', QES);
fprintf('QTS = %.3f\n', QTS);