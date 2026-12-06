clc, clearvars, close all;

% File Inputs
fileMeas = 'Open_Test1_data.dat'; % Part 1 measured data (Dataset A, Test 1)
fileSim  = 'ECE4445DP2_INFBAFFLE_IMPEDACE.csv';% Multisim export (has no header)
fs_search = [20 500]; % Window where the main resonance peak lives
RE = 6.832; % Voice-coil resistance from Part 1 (ohm)

% Loading the measured data and converting dBZ to Z
dataM = readmatrix(fileMeas, 'NumHeaderLines', 1); % Skips the header row
fM = dataM(:,1); % Frequency (Hz)
ZM = 10.^(dataM(:,2)/20); % dB ohms -> linear ohms

% Loading the simulated data
dataS = readmatrix(fileSim);
dataS = dataS(~any(isnan(dataS(:,1:2)), 2), :); % Drops any blank or text rows
fS = dataS(:,1); % Frequency (Hz)
ZS = dataS(:,2); % Impedance magnitude (ohm)

% Finding the resonance peak and fs for each curve
[ZpeakM, kM] = max(ZM(fM >= fs_search(1) & fM <= fs_search(2)));
idxM = find(fM >= fs_search(1) & fM <= fs_search(2));
fsM = fM(idxM(kM));
RESM = ZpeakM - RE;

idxS = find(fS >= fs_search(1) & fS <= fs_search(2));
[ZpeakS, kS] = max(ZS(idxS));
fsS = fS(idxS(kS));
RESS = ZpeakS - RE;

% Minimum between the resonance and the inductive rise
% (searched from just above fs up to 1 kHz, where the inductive rise takes over)
iM = find(fM > fsM & fM <= 1000);
[ZminM, kmM] = min(ZM(iM));
fminM = fM(iM(kmM));
iS = find(fS > fsS & fS <= 1000);
[ZminS, kmS] = min(ZS(iS));
fminS = fS(iS(kmS));

% Values at 1 kHz and 10 kHz
[fMu, uM] = unique(fM);
[fSu, uS] = unique(fS);
Z1kM  = interp1(log10(fMu), ZM(uM), log10(1000));
Z10kM = interp1(log10(fMu), ZM(uM), log10(10000));
Z1kS  = interp1(log10(fSu), ZS(uS), log10(1000));
Z10kS = interp1(log10(fSu), ZS(uS), log10(10000));


% Plotting simulated vs measured on a log-log axis
figure;

loglog(fM, ZM, 'b', 'LineWidth', 1.5);
hold on;
loglog(fS, ZS, 'r--', 'LineWidth', 1.5);

loglog(fsM, ZpeakM, 'bo', 'MarkerFaceColor', 'b');
loglog(fsS, ZpeakS, 'rs', 'MarkerFaceColor', 'r');

yline(RE, '--k');

% Making sure to enforce logarithmic scaling as it keeps
% on showing the vertical axis as linear
set(gca, 'XScale', 'log', 'YScale', 'log');

% Axis limits
xlim([10 30000]);
ylim([1 50]);

grid on;
grid minor;

text(fsM*1.08, ZpeakM, sprintf('  f_s = %.2f Hz, R_E+R_{ES} = %.2f \\Omega (measured)', fsM, ZpeakM), ...
    'VerticalAlignment', 'bottom', 'Color', 'b', 'FontSize', 14);

text(fsS*1.08, ZpeakS, sprintf('  f_s = %.2f Hz, R_E+R_{ES} = %.2f \\Omega (simulated)', fsS, ZpeakS), ...
    'VerticalAlignment', 'top', 'Color', 'r', 'FontSize', 14);
xlabel('Frequency (Hz)');
ylabel('|Z_{VC}| (\Omega)');
title('Simulated (Multisim) vs measured voice-coil impedance magnitude');

legend('Measured |Z_{VC}|', 'Simulated |Z_{VC}|', ...
    'Measured peak', 'Simulated peak', 'R_E', ...
    'Location', 'northwest');
