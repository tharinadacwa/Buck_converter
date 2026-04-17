clc;
clear;
close all;

%% =========================================================
%  CORRECTED CONTROLLER DESIGN FOR ANALOG BUCK CONVERTER
%  Uses Type III compensator because PI / Type II was not
%  giving acceptable phase margin for this plant.
%
%  Plant data taken from report:
%  Vin   = 30 V
%  L     = 33 uH
%  C     = 240 uF
%  Rc    = 5 mOhm
%  Rload = 1.96 Ohm
%  PWM gain = 1/3
%  Feedback gain = 2.5/14
%% =========================================================

s = tf('s');

%% ---------------------------------------------------------
%  SECTION 9.1 TO 9.3  (kept same)
%% ---------------------------------------------------------
Vin   = 30;          % V
L     = 33e-6;       % H
C     = 240e-6;      % F
Rc    = 5e-3;        % ohm
Rload = 1.96;        % ohm

Vramp = 3.0;         % V
Gpwm  = 1 / Vramp;   % PWM gain

Vref  = 2.5;         
Vout  = 14;
H     = Vref / Vout; % feedback factor

% Buck control-to-output transfer function
Gvd = Vin * (1 + s*Rc*C) / (1 + s*(L/Rload + Rc*C) + s^2*L*C);

% Effective plant seen by compensator
Gp = Gpwm * H * Gvd;

fprintf('\n=============================================\n');
fprintf('SECTION 9.1 TO 9.3\n');
fprintf('=============================================\n');
fprintf('Gpwm = %.6f\n', Gpwm);
fprintf('H    = %.6f\n', H);

f_LC   = 1/(2*pi*sqrt(L*C));
f_ESR  = 1/(2*pi*Rc*C);
f_load = 1/(2*pi*Rload*C);

fprintf('f_LC   = %.2f Hz\n', f_LC);
fprintf('f_ESR  = %.2f Hz\n', f_ESR);
fprintf('f_load = %.2f Hz\n', f_load);

%% ---------------------------------------------------------
%  CORRECTED COMPENSATOR DESIGN
%  Type III compensator
%
%  Gc(s) = Kc * (1 + s/wz1)*(1 + s/wz2)
%               --------------------------------
%               s*(1 + s/wp1)*(1 + s/wp2)
%% ---------------------------------------------------------

% Chosen target crossover
fc = 4e3;               % Hz
wc = 2*pi*fc;

% Chosen Type III tuning
fz1 = 1200;             % Hz
fz2 = 1800;             % Hz
fp1 = 50000;            % Hz
fp2 = 132600;           % Hz

wz1 = 2*pi*fz1;
wz2 = 2*pi*fz2;
wp1 = 2*pi*fp1;
wp2 = 2*pi*fp2;

fprintf('\n=============================================\n');
fprintf('CORRECTED TYPE III TUNING\n');
fprintf('=============================================\n');
fprintf('Target crossover fc = %.2f Hz\n', fc);
fprintf('fz1 = %.2f Hz\n', fz1);
fprintf('fz2 = %.2f Hz\n', fz2);
fprintf('fp1 = %.2f Hz\n', fp1);
fprintf('fp2 = %.2f Hz\n', fp2);

%% ---------------------------------------------------------
%  Find Kc so that |T(jwc)| = 1 at target crossover
%% ---------------------------------------------------------

% Magnitude of plant at crossover
Gp_mag_fc   = abs(squeeze(freqresp(Gp, wc)));
Gp_phase_fc = rad2deg(angle(squeeze(freqresp(Gp, wc))));

fprintf('\nPlant at target crossover:\n');
fprintf('|Gp(jwc)| = %.6f (%.2f dB)\n', Gp_mag_fc, 20*log10(Gp_mag_fc));
fprintf('Phase(Gp) = %.2f deg\n', Gp_phase_fc);

% Shape of Type III excluding Kc
shape_mag = ( sqrt(1 + (wc/wz1)^2) * sqrt(1 + (wc/wz2)^2) ) / ...
            ( wc * sqrt(1 + (wc/wp1)^2) * sqrt(1 + (wc/wp2)^2) );

% Required compensator magnitude
Gc_required_mag = 1 / Gp_mag_fc;

% Solve for Kc
Kc = Gc_required_mag / shape_mag;

fprintf('\nCompensator gain calculation:\n');
fprintf('Required |Gc(jwc)| = %.6f (%.2f dB)\n', Gc_required_mag, 20*log10(Gc_required_mag));
fprintf('Calculated Kc = %.6f rad/s\n', Kc);

%% ---------------------------------------------------------
%  Build compensator and open-loop transfer function
%% ---------------------------------------------------------
Gc = Kc * ((1 + s/wz1)*(1 + s/wz2)) / ( s*(1 + s/wp1)*(1 + s/wp2) );

T = Gc * Gp;

%% ---------------------------------------------------------
%  Margins
%% ---------------------------------------------------------
[GM, PM, Wcg, Wcp] = margin(T);

fprintf('\n=============================================\n');
fprintf('OPEN LOOP MARGINS\n');
fprintf('=============================================\n');

if isfinite(GM) && GM > 0
    fprintf('Gain Margin  = %.2f dB\n', 20*log10(GM));
else
    fprintf('Gain Margin  = Inf or not found\n');
end

fprintf('Phase Margin = %.2f deg\n', PM);

if ~isnan(Wcg) && isfinite(Wcg)
    fprintf('Phase crossover frequency = %.2f Hz\n', Wcg/(2*pi));
else
    fprintf('Phase crossover frequency = not found\n');
end

if ~isnan(Wcp) && isfinite(Wcp)
    fprintf('Gain crossover frequency  = %.2f Hz\n', Wcp/(2*pi));
else
    fprintf('Gain crossover frequency  = not found\n');
end

%% ---------------------------------------------------------
%  Manual phase check at target crossover
%% ---------------------------------------------------------
Gc_phase_fc = rad2deg(angle(squeeze(freqresp(Gc, wc))));
T_phase_fc  = rad2deg(angle(squeeze(freqresp(T, wc))));
PM_manual   = 180 + T_phase_fc;

fprintf('\n=============================================\n');
fprintf('MANUAL CHECK AT TARGET CROSSOVER\n');
fprintf('=============================================\n');
fprintf('Phase(Gc) at fc = %.2f deg\n', Gc_phase_fc);
fprintf('Phase(T)  at fc = %.2f deg\n', T_phase_fc);
fprintf('Manual PM       = %.2f deg\n', PM_manual);

%% ---------------------------------------------------------
%  Closed-loop transfer function
%% ---------------------------------------------------------
CL = feedback(T, 1);

%% ---------------------------------------------------------
%  Practical component calculation for report
%  This is a simple frequency-matching estimate.
%  Real analog implementation depends on exact op-amp topology.
%% ---------------------------------------------------------
Rf = 100e3;      % chosen for convenient scaling
fprintf('\n=============================================\n');
fprintf('APPROXIMATE PRACTICAL FREQUENCY COMPONENTS\n');
fprintf('=============================================\n');
fprintf('Assume Rf = %.0f ohm\n', Rf);

Cz1 = 1 / (2*pi*Rf*fz1);
Cz2 = 1 / (2*pi*Rf*fz2);
Cp1 = 1 / (2*pi*Rf*fp1);
Cp2 = 1 / (2*pi*Rf*fp2);

fprintf('Cz1 for fz1 = %.2f pF\n', Cz1*1e12);
fprintf('Cz2 for fz2 = %.2f pF\n', Cz2*1e12);
fprintf('Cp1 for fp1 = %.2f pF\n', Cp1*1e12);
fprintf('Cp2 for fp2 = %.2f pF\n', Cp2*1e12);

fprintf('\nRounded practical values you may try:\n');
fprintf('Cz1 ~ 1.3 nF\n');
fprintf('Cz2 ~ 820 pF or 910 pF\n');
fprintf('Cp1 ~ 33 pF\n');
fprintf('Cp2 ~ 12 pF\n');

%% ---------------------------------------------------------
%  Frequency sweep for different crossover targets
%% ---------------------------------------------------------
fc_list = [3000 3500 4000 4500 5000];
PM_list = zeros(size(fc_list));
GM_list = zeros(size(fc_list));

for k = 1:length(fc_list)
    fc_i = fc_list(k);
    wc_i = 2*pi*fc_i;

    Gp_mag_i = abs(squeeze(freqresp(Gp, wc_i)));

    shape_mag_i = ( sqrt(1 + (wc_i/wz1)^2) * sqrt(1 + (wc_i/wz2)^2) ) / ...
                  ( wc_i * sqrt(1 + (wc_i/wp1)^2) * sqrt(1 + (wc_i/wp2)^2) );

    Kc_i = (1/Gp_mag_i) / shape_mag_i;

    Gc_i = Kc_i * ((1 + s/wz1)*(1 + s/wz2)) / ( s*(1 + s/wp1)*(1 + s/wp2) );
    T_i  = Gc_i * Gp;

    [GM_i, PM_i] = margin(T_i);

    PM_list(k) = PM_i;

    if isfinite(GM_i) && GM_i > 0
        GM_list(k) = 20*log10(GM_i);
    else
        GM_list(k) = NaN;
    end
end

fprintf('\n=============================================\n');
fprintf('PHASE MARGIN SWEEP\n');
fprintf('=============================================\n');
for k = 1:length(fc_list)
    fprintf('fc = %5.0f Hz   -->   PM = %6.2f deg   GM = %6.2f dB\n', ...
        fc_list(k), PM_list(k), GM_list(k));
end

%% ---------------------------------------------------------
%  Step response information
%% ---------------------------------------------------------
info = stepinfo(CL);

fprintf('\n=============================================\n');
fprintf('CLOSED LOOP STEP RESPONSE INFO\n');
fprintf('=============================================\n');
fprintf('Rise Time     = %.6f s\n', info.RiseTime);
fprintf('Settling Time = %.6f s\n', info.SettlingTime);
fprintf('Overshoot     = %.2f %%\n', info.Overshoot);
fprintf('Peak          = %.6f\n', info.Peak);

%% ---------------------------------------------------------
%  Plots
%% ---------------------------------------------------------

% Plant only
figure;
margin(Gp);
grid on;
title('Effective Plant Gp(s) = Gpwm * H * Gvd(s)');

% Compensator only
figure;
bode(Gc);
grid on;
title('Type III Compensator Gc(s)');

% Open-loop
figure;
margin(T);
grid on;
title('Open-Loop Response with Corrected Type III Compensator');

% Closed-loop Bode
figure;
bode(CL);
grid on;
title('Closed-Loop Transfer Function');

% Step response
figure;
step(CL);
grid on;
title('Closed-Loop Step Response');

% Sweep plot
figure;
plot(fc_list, PM_list, 'o-', 'LineWidth', 1.5);
grid on;
xlabel('Target crossover frequency (Hz)');
ylabel('Phase margin (deg)');
title('Phase Margin vs Target Crossover Frequency');

%% ---------------------------------------------------------
%  Display transfer functions
%% ---------------------------------------------------------
fprintf('\n=============================================\n');
fprintf('TRANSFER FUNCTIONS\n');
fprintf('=============================================\n');
disp('Buck plant Gvd(s) = ');
Gvd

disp('Effective plant Gp(s) = ');
Gp

disp('Type III compensator Gc(s) = ');
Gc

disp('Open-loop transfer T(s) = ');
T

disp('Closed-loop transfer CL(s) = ');
CL