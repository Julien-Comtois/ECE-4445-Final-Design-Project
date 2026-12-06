clc, clearvars, close all;

% File Inputs
filename = 'Open_Test1_data.dat';

% Loading the data and converting dBZ to Z
data = readmatrix(filename, 'NumHeaderLines', 1); % Skips the header row
f = data(:,1); % Frequency (Hz)
mag_dB = data(:,2); % Impedance magnitude (dBZ)
Zmag = 10.^(mag_dB/20); % dB ohms to ohms

% Circuit component values (change these to tweak the model)
RE = 6.832; % Voice-coil resistance (ohm)
Le = 0.16064; % Lossy inductor coefficient
n = 0.4543; % Lossy inductor exponent
LE = 1.465e-3; % Lossless inductor (H)
Bl = 8.032; % Transducer constant (T*m)
RMS = 2.313; % Mechanical resistance (N*s/m)
MMD = 0.02274; % Diaphragm mass (kg)
CMS = 3.291e-4; % Mechanical compliance (m/N)
MA1 = 2.657; % Acoustic air-load mass, one side (kg/m^4)
a = 0.12; % Effective piston radius (m)
SD = pi*a^2; % Piston area (m^2)


% Modeled voice-coil impedance
w = 2*pi*f; % Radian frequency
jw = 1j*w;
Zlossy = (jw).^n * Le; % Lossy inductor
Zlossless = jw*LE; % Lossless inductor
ZLE_model = Zlossy.*Zlossless ./ (Zlossy + Zlossless); % Parallel combination of the two inductors
Zmot_model = Bl^2 ./ (RMS + jw*(MMD + 2*SD^2*MA1) + 1./(jw*CMS)); % Motional impedance
ZVC_model = RE + ZLE_model + Zmot_model; % Full modeled voice-coil impedance

% Plotting measured vs modeled magnitude on a log-log axis
figure;
loglog(f, Zmag, 'b', 'LineWidth', 1.5); hold on; grid on;
loglog(f, abs(ZVC_model), 'r--', 'LineWidth', 1.5);
xlabel('Frequency (Hz)'); ylabel('|Z_{VC}| (\Omega)');
title('Measured vs modeled voice-coil impedance magnitude');
legend('Measured |Z_{VC}|', 'Modeled |Z_{VC}|', 'Location', 'northwest');

%%
clc, clearvars, close all;
% File Inputs
filename = 'Open_Test1_data.dat';
% Loading the data and converting dBZ to Z
data = readmatrix(filename, 'NumHeaderLines', 1); % Skips the header row
f = data(:,1); % Frequency (Hz)
mag_dB = data(:,2); % Impedance magnitude (dBZ)
Zmag = 10.^(mag_dB/20); % dB ohms to ohms
% Circuit component values (change these to tweak the model)
RE = 6.832; % Voice-coil resistance (ohm)
Le = 0.16064; % Lossy inductor coefficient
n = 0.4562; % Lossy inductor exponent
LE = 1.345e-3; % Lossless inductor (H)
Bl = 7.937; % Transducer constant (T*m)
RMS = 2.277; % Mechanical resistance (N*s/m)
MMD = 0.02274; % Diaphragm mass (kg)
CMS = 3.351e-4; % Mechanical compliance (m/N)
MA1 = 2.657; % Acoustic air-load mass, one side (kg/m^4)
a = 0.12; % Effective piston radius (m)
SD = pi*a^2; % Piston area (m^2)
% Modeled voice-coil impedance
w = 2*pi*f; % Radian frequency
jw = 1j*w;
Zlossy = (jw).^n * Le; % Lossy inductor
Zlossless = jw*LE; % Lossless inductor
ZLE_model = Zlossy.*Zlossless ./ (Zlossy + Zlossless); % Parallel combination of the two inductors
Zmot_model = Bl^2 ./ (RMS + jw*(MMD + 2*SD^2*MA1) + 1./(jw*CMS)); % Motional impedance
ZVC_model = RE + ZLE_model + Zmot_model; % Full modeled voice-coil impedance
% Plotting measured vs modeled magnitude on a log-log axis
figure;
loglog(f, Zmag, 'b', 'LineWidth', 1.5); hold on; grid on;
loglog(f, abs(ZVC_model), 'r--', 'LineWidth', 1.5);
xlabel('Frequency (Hz)'); ylabel('|Z_{VC}| (\Omega)');
title('Measured vs modeled voice-coil impedance magnitude');
legend('Measured |Z_{VC}|', 'Modeled |Z_{VC}|', 'Location', 'northwest');
