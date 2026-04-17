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

%% Useful frequencies
f_LC  = 1/(2*pi*sqrt(L*C));
f_ESR = 1/(2*pi*Rc*C);

fprintf('f_LC  = %.2f Hz\n', f_LC);
fprintf('f_ESR = %.2f Hz\n', f_ESR);

%% Type II compensator
% Gc(s) = Kc*(1+s/wz)/(s*(1+s/wp))

fc = 4000;               % target crossover in Hz
wc = 2*pi*fc;

fz = f_LC;               % zero near LC pole
fp = 50000;              % high-frequency pole
wz = 2*pi*fz;
wp = 2*pi*fp;

% Plant magnitude at crossover
Gp_mag_fc = abs(squeeze(freqresp(Gp,wc)));

% Type II magnitude shape without Kc
shape_mag = sqrt(1 + (wc/wz)^2) / ( wc * sqrt(1 + (wc/wp)^2) );

% Required Kc so |T(jwc)| = 1
Kc = (1 / Gp_mag_fc) / shape_mag;

Gc2 = Kc * (1 + s/wz) / ( s * (1 + s/wp) );
T2  = Gc2 * Gp;

%% Margins
[GM2, PM2, Wcg2, Wcp2] = margin(T2);

fprintf('\n===== TYPE II COMPENSATOR =====\n');
fprintf('Kc = %.4f\n', Kc);
fprintf('fz = %.2f Hz\n', fz);
fprintf('fp = %.2f Hz\n', fp);
fprintf('Phase Margin = %.2f deg\n', PM2);

if isfinite(GM2) && GM2 > 0
    fprintf('Gain Margin  = %.2f dB\n', 20*log10(GM2));
else
    fprintf('Gain Margin  = Inf or not found\n');
end

if ~isnan(Wcp2) && isfinite(Wcp2)
    fprintf('Gain crossover = %.2f Hz\n', Wcp2/(2*pi));
end

%% Manual phase check at fc
Gc_phase_fc = rad2deg(angle(squeeze(freqresp(Gc2,wc))));
Gp_phase_fc = rad2deg(angle(squeeze(freqresp(Gp,wc))));
T_phase_fc  = rad2deg(angle(squeeze(freqresp(T2,wc))));
PM_manual   = 180 + T_phase_fc;

fprintf('\nPhase of Gc at fc = %.2f deg\n', Gc_phase_fc);
fprintf('Phase of Gp at fc = %.2f deg\n', Gp_phase_fc);
fprintf('Phase of T  at fc = %.2f deg\n', T_phase_fc);
fprintf('Manual PM        = %.2f deg\n', PM_manual);

%% Plots
figure;
margin(T2);
grid on;
title('Open-Loop Response with Type II Compensator');

figure;
bode(T2);
grid on;
title('Bode Plot - Type II Compensator');