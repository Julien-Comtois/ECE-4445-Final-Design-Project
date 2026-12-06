clc, clearvars, close all;

% File Inputs
filename  = 'Open_Test1_data.dat';
fs_search = [20 500]; % Smaller window where the main resonance peak lives for computation

% Loading the data and converting dBZ to Z
data = readmatrix(filename, 'NumHeaderLines', 1); % Skips the header row
f = data(:,1); % Frequency (Hz)
mag_dB = data(:,2); % Impedance magnitude (dBZ)
phase_deg = data(:,3); % Phase (degrees)

Zmag = 10.^(mag_dB/20); % dB ohms -> linear ohms
Z = Zmag .* exp(1j*deg2rad(phase_deg)); % complex Z (needed for for Z_LE)

% Getting R_E from the first data point
RE = 6.832;

% Finding f_s and the resonance peak
idx = find(f >= fs_search(1) & f <= fs_search(2)); % only looking inside the smaller window we created
[Zpeak, k] = max(Zmag(idx)); % resonance peak = R_E + R_ES
k = idx(k); % corresponding index in the full data set to then locate fs
fs = f(k); % resonance frequency
RES = Zpeak - RE; % R_ES
R1 = sqrt(RE*(RE + RES)); % geometric mean of RE and peak

% Finding f1 and f2 (where |Z| = R1, either side of the peak)
% Our data is discrete points, so no point lands exactly on R1.
% Instead, we grab the data point just before and just after R1,
% then draw a straight line between them to estimate the exact crossing.

% Left of peak: last point below R1 (just before the curve crosses R1 going up)
kL = find(Zmag(1:k) < R1, 1, 'last');
% Straight-line estimate of the frequency between that point and the next one
f1 = interp1(Zmag(kL:kL+1), f(kL:kL+1), R1);

% Right of peak: first point below R1 (just after the curve crosses R1 going down)
kU = k - 1 + find(Zmag(k:end) < R1, 1, 'first');
% Straight-line estimate of the frequency between the previous point and that one
f2 = interp1(Zmag(kU-1:kU), f(kU-1:kU), R1);

% Calculating the quality factors
QMS = fs/(f2 - f1) * sqrt((RE + RES)/RE);
QES = QMS * RE/RES;
QTS = QES*QMS / (QES+QMS);

% Printing the results
fprintf('RE = %.3f ohm (first data point, f = %.1f Hz)\n', RE, f(1));
fprintf('fs = %.2f Hz\n', fs);
fprintf('Peak = %.3f ohm (RE + RES)\n', Zpeak);
fprintf('RES = %.3f ohm\n', RES);
fprintf('R1 = %.3f ohm\n', R1);
fprintf('f1 = %.2f Hz,  f2 = %.2f Hz\n', f1, f2);
fprintf('QMS = %.3f\n', QMS);
fprintf('QES = %.3f\n', QES);
fprintf('QTS = %.3f\n', QTS);

% Plotting and labeling our calculated data points on a log-log axis
figure;
loglog(f, Zmag, 'b', 'LineWidth', 1.5); hold on; grid on;
loglog(fs, Zpeak, 'ro', 'MarkerFaceColor', 'r');
loglog([f1 f2], [R1 R1], 'gs', 'MarkerFaceColor', 'g');
loglog(f(1), RE, 'm^', 'MarkerFaceColor', 'm');
yline(RE, '--k');
xlabel('Frequency (Hz)'); ylabel('|Z_{VC}| (\Omega)');
title('Measured voice-coil impedance, Dataset B (closed box)');
legend('Measured |Z_{VC}|', 'f_s, R_E+R_{ES}', 'f_1, f_2 at R_1', ...
       'R_E (first point)', 'R_E', 'Location', 'northwest');

%% Inductance parameters (Z_LE)
clc, close all;
% Overriding the variables with the averaged Dataset A values
RE = 6.832;
fs = 47.42;
QMS = 4.398;
QES = 1.086;
RES = RE*QMS/QES; % recomputed from the averaged values

% Frequencies where we chose to pick the two points
fpt1 = 1493.0; % lower point, where the +1 slope of the lossless inductor matters more
fpt2 = 8048.8; % higher point, where the +n slope of the lossy inductor matters more

x = f/fs;
Zmot = RES * (1j*x/QMS) ./ (1 - x.^2 + 1j*x/QMS);
ZLE = Z - RE - Zmot; % complex inductive impedance

% Locating index of the picked frequency points in the dataset
[~, i1] = min(abs(f - fpt1));
[~, i2] = min(abs(f - fpt2));
w1 = 2*pi*f(i1);
w2 = 2*pi*f(i2);
Z1 = ZLE(i1);
Z2 = ZLE(i2);

% Admittances
Y1 = 1/Z1;
Y2 = 1/Z2;

% Solving for n, Le, and LE
n = log(real(Y1)/real(Y2)) / log(w2/w1);
Le = cos(n*pi/2) / (w1^n * real(Y1));
LE = -1 / (w1 * (imag(Y1) + sin(n*pi/2)/(w1^n * Le)));

% Printing the results
fprintf('Point 1: f = %.1f Hz, |ZLE| = %.3f ohm, phase = %.1f deg\n', f(i1), abs(Z1), rad2deg(angle(Z1)));
fprintf('Point 2: f = %.1f Hz, |ZLE| = %.3f ohm, phase = %.1f deg\n', f(i2), abs(Z2), rad2deg(angle(Z2)));
fprintf('n = %.4f\n', n);
fprintf('Le = %.5f\n', Le);
fprintf('LE = %.6f H\n', LE);

% Modeled inductor impedances
w = 2*pi*f;
Zlossy = (1j*w).^n * Le; % lossy inductor
Zlossless = 1j*w*LE; % lossless inductor
Zpar = 1 ./ (1./Zlossy + 1./Zlossless); % parallel combination

% Plottin the measured vs modeled inductor impedances with the two picked points labeled
figure;
loglog(f, abs(ZLE), 'b', 'LineWidth', 1.5); hold on; grid on;
loglog(f, abs(Zlossy), 'g--', 'LineWidth', 1.2);
loglog(f, abs(Zlossless), 'm--', 'LineWidth', 1.2);
loglog(f, abs(Zpar), 'r', 'LineWidth', 1.5);
loglog([f(i1) f(i2)], [abs(Z1) abs(Z2)], 'ko', 'MarkerFaceColor', 'y', 'MarkerSize', 8);
text(f(i1), abs(Z1), sprintf('  Point 1: %.0f Hz', f(i1)), 'VerticalAlignment', 'top');
text(f(i2), abs(Z2), sprintf('  Point 2: %.0f Hz', f(i2)), 'VerticalAlignment', 'top');
xlabel('Frequency (Hz)'); ylabel('Impedance magnitude (\Omega)');
title('Measured Z_{LE} vs modeled lossy, lossless, and parallel inductors');
legend('Measured |Z_{LE}|', 'Lossy |(j\omega)^n L_e|', 'Lossless |j\omega L_E|', ...
       'Parallel combination', 'Chosen points', 'Location', 'northwest');