clc;
clear;
close all;

s = tf('s');

%% Buck plant from report
Vin   = 30;
L     = 33e-6;
C     = 240e-6;
Rc    = 5e-3;
Rload = 1.96;

Gpwm = 1/3;
H    = 2.5/14;

Gvd = Vin*(1 + s*Rc*C) / (1 + s*(L/Rload + Rc*C) + s^2*L*C);
Gp  = Gpwm * H * Gvd;

%% Type I compensator
% Gc(s) = Kc/s

fc = 4000;                 % target crossover in Hz
wc = 2*pi*fc;

% Magnitude of plant at crossover
Gp_mag_fc = abs(squeeze(freqresp(Gp,wc)));

% For Type I:
% |Gc(jw)| = Kc / w
% Need |Gc*Gp| = 1 at crossover
Kc = wc / Gp_mag_fc;

Gc1 = Kc / s;
T1  = Gc1 * Gp;

%% Margins
[GM1, PM1, Wcg1, Wcp1] = margin(T1);

fprintf('===== TYPE I COMPENSATOR =====\n');
fprintf('Kc = %.4f\n', Kc);
fprintf('Phase Margin = %.2f deg\n', PM1);

if isfinite(GM1) && GM1 > 0
    fprintf('Gain Margin  = %.2f dB\n', 20*log10(GM1));
else
    fprintf('Gain Margin  = Inf or not found\n');
end

if ~isnan(Wcp1) && isfinite(Wcp1)
    fprintf('Gain crossover = %.2f Hz\n', Wcp1/(2*pi));
end

%% Plots
figure;
margin(T1);
grid on;
title('Open-Loop Response with Type I Compensator');

figure;
bode(T1);
grid on;
title('Bode Plot - Type I Compensator');