%% ========================================================================
%  BUCK CONVERTER PLANT G_vd(s) -- BODE + ROOT LOCUS
%
%  This analyzes the PLANT ONLY (open-loop, no compensator, no feedback).
%
%               Vin * (1 + s*Rc*C)
%  G_vd(s) = -------------------------------------
%            1 + s*(L/R + Rc*C) + s^2 * L*C
%
%  Produces:
%    1. Bode magnitude plot
%    2. Bode phase plot
%    3. Root locus
% =========================================================================

clear; clc; close all;

%% ----- PARAMETERS -----
Vin = 30;           % Input voltage (V)
L   = 33e-6;        % Inductance (H)
C   = 240e-6;       % Output capacitance (F)
Rc  = 5e-3;         % ESR (Ohm)
R   = 1.96;         % Load resistance at 100 W (Ohm)

%% ----- BUILD PLANT TRANSFER FUNCTION -----
% G_vd(s) = Vin*(1 + s*Rc*C) / (1 + s*(L/R + Rc*C) + s^2*L*C)

num = Vin * [Rc*C, 1];
den = [L*C, (L/R + Rc*C), 1];
Gvd = tf(num, den);

fprintf('=== PLANT TRANSFER FUNCTION G_vd(s) ===\n');
Gvd

%% ----- POLES AND ZEROS -----
z = zero(Gvd);
p = pole(Gvd);

fprintf('POLES:\n');
for k = 1:length(p)
    fprintf('  p%d = %+.2f %+.2fj   |p|/(2pi) = %.1f Hz\n', ...
        k, real(p(k)), imag(p(k)), abs(p(k))/(2*pi));
end
fprintf('ZEROS:\n');
for k = 1:length(z)
    fprintf('  z%d = %+.2e         |z|/(2pi) = %.1f Hz\n', ...
        k, real(z(k)), abs(z(k))/(2*pi));
end
fprintf('\n');

%% ----- CHARACTERISTIC FREQUENCIES -----
f_LC  = 1/(2*pi*sqrt(L*C));
f_ESR = 1/(2*pi*Rc*C);
Q     = R*sqrt(C/L);

fprintf('f_LC  = %.1f Hz  (LC resonance)\n', f_LC);
fprintf('f_ESR = %.1f Hz  (ESR zero)\n', f_ESR);
fprintf('Q     = %.3f     (quality factor)\n\n', Q);

%% ----- FIGURE 1: BODE MAGNITUDE -----
figure('Name','Bode Magnitude','Position',[50 50 900 450]);
w = logspace(log10(2*pi*1), log10(2*pi*1e6), 800);
[mag, phase] = bode(Gvd, w);
mag_dB = squeeze(20*log10(mag));
phase  = squeeze(phase);
f      = w/(2*pi);

semilogx(f, mag_dB, 'b', 'LineWidth', 2);
hold on; grid on; grid minor;
xline(f_LC,  '--k', 'f_{LC}',  'LineWidth', 1.2);
xline(f_ESR, '--r', 'f_{ESR}', 'LineWidth', 1.2);
yline(20*log10(Vin), ':', sprintf('DC gain = %.1f dB', 20*log10(Vin)));
xlabel('Frequency (Hz)','FontSize',11);
ylabel('|G_{vd}(j\omega)|  (dB)','FontSize',11);
title('Bode MAGNITUDE of Plant G_{vd}(s)','FontSize',12,'FontWeight','bold');
xlim([1 1e6]); ylim([-40 50]);

%% ----- FIGURE 2: BODE PHASE -----
figure('Name','Bode Phase','Position',[100 100 900 450]);
semilogx(f, phase, 'b', 'LineWidth', 2);
hold on; grid on; grid minor;
xline(f_LC,  '--k', 'f_{LC}',  'LineWidth', 1.2);
xline(f_ESR, '--r', 'f_{ESR}', 'LineWidth', 1.2);
yline(-90,  ':',  '-90 deg');
yline(-180, ':r', '-180 deg');
xlabel('Frequency (Hz)','FontSize',11);
ylabel('\angle G_{vd}(j\omega)  (deg)','FontSize',11);
title('Bode PHASE of Plant G_{vd}(s)','FontSize',12,'FontWeight','bold');
xlim([1 1e6]); ylim([-200 10]);

%% ----- FIGURE 3: ROOT LOCUS (THREE VIEWS) -----
% The LC poles are at ~11,000 rad/s while the ESR zero is at ~833,000 rad/s.
% A single plot can't show both clearly, so we draw THREE views.

% ----- VIEW A: Zoomed on the LC poles (where the action is) -----
figure('Name','Root Locus -- Zoomed on LC poles','Position',[150 50 900 700]);
rlocus(Gvd);
hold on; grid on; sgrid;
plot(real(p), imag(p), 'rx', 'MarkerSize', 18, 'LineWidth', 3);
plot(real(z), imag(z), 'bo', 'MarkerSize', 18, 'LineWidth', 3);
xlim([-3000, 500]);
ylim([-15000, 15000]);
title({'Root Locus of Plant G_{vd}(s)'; ...
       'VIEW A: Zoomed on LC poles (\omega_n = 11,242 rad/s)'}, ...
       'FontSize',12,'FontWeight','bold');
xlabel('Real axis (s^{-1})','FontSize',11);
ylabel('Imaginary axis (s^{-1})','FontSize',11);
legend({'Root locus','Asymptotes','Open-loop poles (red x)','Open-loop zero (blue o)'}, ...
       'Location','northwest','FontSize',10);

% Annotate the poles
text(real(p(1))+100, imag(p(1))+500, ...
    sprintf('  p_1 = %.0f + j%.0f', real(p(1)), imag(p(1))), ...
    'Color','r','FontSize',10,'FontWeight','bold');
text(real(p(2))+100, imag(p(2))-800, ...
    sprintf('  p_2 = %.0f + j%.0f', real(p(2)), imag(p(2))), ...
    'Color','r','FontSize',10,'FontWeight','bold');

% ----- VIEW B: Medium range showing how poles migrate -----
figure('Name','Root Locus -- Medium range','Position',[200 100 900 700]);
rlocus(Gvd);
hold on; grid on; sgrid;
plot(real(p), imag(p), 'rx', 'MarkerSize', 18, 'LineWidth', 3);
plot(real(z), imag(z), 'bo', 'MarkerSize', 18, 'LineWidth', 3);
xlim([-1e6, 1e5]);
ylim([-6e5, 6e5]);
title({'Root Locus of Plant G_{vd}(s)'; ...
       'VIEW B: Medium range -- shows branches migrating toward zero'}, ...
       'FontSize',12,'FontWeight','bold');
xlabel('Real axis (s^{-1})','FontSize',11);
ylabel('Imaginary axis (s^{-1})','FontSize',11);
legend({'Root locus','Asymptotes','Open-loop poles (red x)','Open-loop zero (blue o)'}, ...
       'Location','northwest','FontSize',10);

% Annotate pole and zero locations
text(real(p(1))-2e5, imag(p(1))+5e4, 'LC poles', ...
    'Color','r','FontSize',11,'FontWeight','bold');
text(real(z(1))-1.5e5, -1e5, 'ESR zero', ...
    'Color','b','FontSize',11,'FontWeight','bold');

% ----- VIEW C: Full MATLAB default view -----
figure('Name','Root Locus -- Full view','Position',[250 150 900 700]);
rlocus(Gvd);
hold on; grid on; sgrid;
plot(real(p), imag(p), 'rx', 'MarkerSize', 18, 'LineWidth', 3);
plot(real(z), imag(z), 'bo', 'MarkerSize', 18, 'LineWidth', 3);
title({'Root Locus of Plant G_{vd}(s)'; ...
       'VIEW C: Full range (MATLAB default axis)'}, ...
       'FontSize',12,'FontWeight','bold');
xlabel('Real axis (s^{-1})','FontSize',11);
ylabel('Imaginary axis (s^{-1})','FontSize',11);
legend({'Root locus','Asymptotes','Open-loop poles (red x)','Open-loop zero (blue o)'}, ...
       'Location','northwest','FontSize',10);

fprintf('Done. 5 figures plotted:\n');
fprintf('  Fig 1: Bode magnitude\n');
fprintf('  Fig 2: Bode phase\n');
fprintf('  Fig 3: Root locus -- zoomed on LC poles\n');
fprintf('  Fig 4: Root locus -- medium range\n');
fprintf('  Fig 5: Root locus -- full view\n');