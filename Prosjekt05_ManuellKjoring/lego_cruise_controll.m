%========================================================================== 
% CRUISEKONTROLL – LEGO EV3
% Holder konstant hastighet selv når roboten dytter en gjenstand
%========================================================================== 

clear; close all; clc

online = true;          % Sett til false for å teste uten EV3
plotting = true;

% Ønsket hastighet (deg/s)
ref_speed = 10;

% Hjulradius (cm)
r = 2.8;

% PID-parametre
Kp = 0.08;
Ki = 0.35;
Kd = 0.02;
tau_e = 0.25;       % filter for D-ledd
I_max = 100;
I_min = -100;

%--------------------------------------------------------------------------

if online
    mylego = legoev3('USB');

    motorA = motor(mylego,'A');
    motorB = motor(mylego,'B');
    motorA.resetRotation;
    motorB.resetRotation;
    joystick = vrjoystick(1);
    [JoyAxes,JoyButtons] = HentJoystickVerdier(joystick);
else
    error("Offline-modus ikke implementert for cruisekontroll.");
    if k==length(Tid)
        JoyMainSwitch=1
    end
    
end

%--------------------------------------------------------------------------

k = 0;
t_prev = 0;

% Initialverdier
x1A_f = 0;
x2A = 0;
e_f = 0;
e_f_old = 0;   % <-- add this
I = 0;
e_old = 0;
JoyMainSwitch=0;

fig1 = figure;

%========================================================================== 
% HOVEDLØKKE
%========================================================================== 

while ~JoyMainSwitch

    k = k + 1;

    % Tid
    if k == 1
        tic;
        t(k) = 0;
    else
        t(k) = toc;
    end

    Ts = t(k) - t_prev;
    t_prev = t(k);

    %----------------------------------------------------------------------
    % MÅLINGER
    %----------------------------------------------------------------------
    posA(k) = double(motorA.readRotation);

    if k == 1
        x1A_f = posA(1);
        x2A(k) = 0;
    else
        % Filtrert posisjon
        alpha_pos = 1 - exp(-Ts/0.2);
        x1A_f = (1-alpha_pos)*x1A_f + alpha_pos*posA(k);

        % Hastighet (deg/s)
        x2A(k) = (x1A_f - x1A_f_prev) / Ts;
    end

    x1A_f_prev = x1A_f;

    %----------------------------------------------------------------------
    % HASTIGHET I CM/S
    %----------------------------------------------------------------------
    v_cm_s(k) = x2A(k) * pi/180 * r;

    %----------------------------------------------------------------------
    % PID-REGULATOR
    %----------------------------------------------------------------------
    e = ref_speed - x2A(k);

    % P-del
    P = Kp * e;

    % I-del (trapesmetoden)
    I = I + Ki * Ts * (e + e_old)/2;
    I = max(min(I, I_max), I_min);

    % Filtrering av e for D-ledd
    alpha_e = 1 - exp(-Ts/tau_e);
    e_f = (1-alpha_e)*e_f + alpha_e*e;

    % D-del
    D = Kd * (e_f - e_f_old) / Ts;
    e_f_old = e_f;

    % Totalpådrag
    u = P + I + D;

    % Begrensning
    u = max(min(u, 100), -100);

    %----------------------------------------------------------------------
    % SETT MOTORPÅDRAG
    %----------------------------------------------------------------------
   if online
    motorA.Speed = u;
    motorB.Speed = u;
    start(motorA)
    start(motorB)
   end

    e_old = e;

    %----------------------------------------------------------------------
    % PLOTTING
    %----------------------------------------------------------------------
    if plotting || JoyMainSwitch  
        figure(fig1)

        subplot(3,1,1)
        plot(t(1:k), x2A(1:k), 'b', t(1:k), ref_speed*ones(1,k), 'r--')
        ylabel('Hastighet [deg/s]')
        title('Cruisekontroll – Målt hastighet og referanse')
        grid on

        subplot(3,1,2)
        plot(t(1:k), v_cm_s(1:k), 'k')
        ylabel('Hastighet [cm/s]')
        title('Hastighet i cm/s')
        grid on

        subplot(3,1,3)
        plot(t(1:k), u*ones(1,k), 'm')
        ylabel('Pådrag')
        xlabel('Tid [s]')
        title('Motorpådrag')
        grid on

        drawnow
    end
    
end
if online 
    % For ryddig og oversiktlig kode, kan det v�re lurt � slette
    % de sensorene og motoren som ikke brukes.
    stop(motorA);
    stop(motorB);
   % stop(motorC);
   % stop(motorD);
end
JoyMainSwitch=1