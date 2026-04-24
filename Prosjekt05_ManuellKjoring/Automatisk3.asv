%++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% Automatisk kjøring med P-regulator (ONLINE / OFFLINE)
%
% Bygger på:
% - Kapittel 8: P-regulator
% - Kapittel 9: r(k)=Lys(1), e(k)=r(k)-y(k), kvalitetsmål
% - Kapittel 10.1: automatisk kjøring langs banen med u0 > 0
%++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

clear; close all; clc

%========================================================================== 
% EXPERIMENT SETUP, FILENAME AND FIGURE
online   = true;                 % true = EV3, false = lagret .mat-fil
plotting = true;                % anbefalt false ved endelig kjøring
filename = 'kriftoffer_u15_kp1.5.mat';       % brukes ved offline

% Regulatorparametre
Kp = 1.5;                       % startverdi, juster senere
u0_nom = 15;                     % grunnpådrag når kjøringen er rolig
u0_mid = 10;                      % grunnpådrag ved middels avvik
u0_low = 8;                      % grunnpådrag ved stort avvik

% Begrensninger
uP_max = 100;                     % begrens P-leddet
u_min  = -100;
u_max  = 100;
Tmax   = 30;                     % maks kjøretid [s]

if online
    % LEGO EV3
    mylego = legoev3('USB');

    % Sensorer
    myColorSensor = colorSensor(mylego);
    myGyroSensor  = gyroSensor(mylego);
    resetRotationAngle(myGyroSensor);

    % Motorer
    motorA = motor(mylego,'A');
    motorA.resetRotation;
    motorB = motor(mylego,'B');
    motorB.resetRotation;

    % Joystick
    joystick = vrjoystick(1);
    [JoyAxes, JoyButtons] = HentJoystickVerdier(joystick);
else
    load(filename)
    online = false;
end

fig1 = figure;
drawnow

JoyMainSwitch = 0;
ferdig = 0;
k = 0;
uteTeller = 0;

%========================================================================== 
while ~ferdig && ~JoyMainSwitch

    %++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
    % GET TIME AND MEASUREMENT
    k = k + 1;

    if online
        if k == 1
            playTone(mylego,500,0.1)
            tic
            t(1) = 0;
        else
            t(k) = toc;
        end

        % Målinger
        Lys(k)       = double(readLightIntensity(myColorSensor,'reflected'));
        GyroAngle(k) = double(readRotationAngle(myGyroSensor));

        VinkelPosMotorA(k) = double(motorA.readRotation);
        VinkelPosMotorB(k) = double(motorB.readRotation);
         % Joystick
        [JoyAxes, JoyButtons] = HentJoystickVerdier(joystick);
        JoyMainSwitch = JoyButtons(1);

    else
        if k == length(t)
            ferdig = 1;
        end

        if plotting
            pause(0.03)
        end
    end

    %++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
    % CALCULATIONS

    % Utgang
    y(k) = Lys(k);

    % Referanse og samplingstid
    if k == 1
        r0 = Lys(1);             % kapittel 9
        r(k) = r0;

        Ts(k) = 0;
        y_f(k) = y(k);           % filtrert lysmåling
        e(k) = r(k) - y_f(k);

        IAE(k) = 0;
        MAE(k) = abs(e(k));
        TVA(k) = 0;
        TVB(k) = 0;

        y_mean(k) = y(k);
        y_std(k)  = 0;
    else
        r(k) = r0;
        Ts(k) = t(k) - t(k-1);

        % Enkel filtrering av målesignalet
        alpha = 0.80;
        y_f(k) = alpha*y_f(k-1) + (1-alpha)*y(k);

        % Avvik
        e(k) = r(k) - y_f(k);

        % Kvalitetsmål underveis
        IAE(k) = IAE(k-1) + (abs(e(k)) + abs(e(k-1))) / 2 * Ts(k);
        MAE(k) = ((k-1)*MAE(k-1) + abs(e(k))) / k;

        y_mean(k) = mean(y(1:k));
        y_std(k)  = std(y(1:k));
    end

    %++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
    % P-REGULATOR
    % Kapittel 8: P-del = Kp * e
    uP(k) = Kp * e(k);

    % Begrens P-delen
    uP(k) = max(min(uP(k),uP_max),-uP_max);

    % La basispådraget avta i sving / stort avvik
    % I tråd med kapittel 10.1
    if abs(e(k)) < 4
        u0(k) = u0_nom;
    elseif abs(e(k)) < 10
        u0(k) = u0_mid;
    else
        u0(k) = u0_low;
    end

    % Motorpådrag
    % OBS: Hvis roboten svinger feil vei, bytt om på fortegnene under.
    u_A(k) = u0(k) - uP(k);
    u_B(k) = u0(k) + uP(k);

    % Begrens totale pådrag
    u_A(k) = max(min(u_A(k),u_max),u_min);
    u_B(k) = max(min(u_B(k),u_max),u_min);

    % Total variasjon
    if k > 1
        TVA(k) = TVA(k-1) + abs(u_A(k) - u_A(k-1));
        TVB(k) = TVB(k-1) + abs(u_B(k) - u_B(k-1));
    end

    %++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
    % SET MOTOR POWER
    if online
        motorA.Speed = u_A(k);
        motorB.Speed = u_B(k);

        start(motorA)
        start(motorB)
    end

    %++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
    % STOPPBETINGELSER
    if (y(k) < 5) || (y(k) > 70) || (abs(e(k)) > 25)
        uteTeller = uteTeller + 1;
    else
        uteTeller = 0;
    end

    if uteTeller >= 3
        disp('Roboten ser ut til å ha kjørt ut av banen.')
        ferdig = 1;
    end

    if t(k) >= Tmax
        disp('Maks kjøretid nådd.')
        ferdig = 1;
    end

    %++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
    % PLOT DATA
    if plotting || ferdig
        figure(fig1)

        subplot(3,1,1)
        plot(t(1:k), y(1:k), 'b', t(1:k), r(1:k), 'r--')
        title('Lysmåling og referanse')
        ylabel('Lys')
        legend('y(k)','r(k)','Location','best')
        grid on

        subplot(3,1,2)
        plot(t(1:k), e(1:k), 'k')
        title('Reguleringsavvik')
        ylabel('e(k)')
        grid on

        subplot(3,1,3)
        plot(t(1:k), u_A(1:k), 'b', t(1:k), u_B(1:k), 'r')
        title('Motorpådrag')
        xlabel('Tid [s]')
        ylabel('Pådrag')
        legend('u_A','u_B','Location','best')
        grid on

        drawnow
    end
end

%========================================================================== 
% STOP MOTORS
if online
    stop(motorA);
    stop(motorB);
end

%========================================================================== 
% SLUTTVERDIER
referanse       = r(1);
middelverdi_y   = mean(y);
standardavvik_y = std(y);
IAE_slutt       = IAE(end);
MAE_slutt       = MAE(end);
TVA_slutt       = TVA(end);
TVB_slutt       = TVB(end);
Ts_mean         = mean(Ts(2:end));
kjoeretid       = t(end);
antall_malinger = k;

% Lagre data
%save('AutoP_03.mat', ...
 %   't','Ts','Lys','y','y_f','r','e','uP','u0','u_A','u_B', ...
  %  'GyroAngle','VinkelPosMotorA','VinkelPosMotorB', ...
   % 'IAE','MAE','TVA','TVB','y_mean','y_std', ...
    %'referanse','middelverdi_y','standardavvik_y', ...
    %'IAE_slutt','MAE_slutt','TVA_slutt','TVB_slutt', ...
    %'Ts_mean','kjoeretid','antall_malinger','Kp');

%========================================================================== 
% EKSTRA FIGUR
figure

subplot(4,2,1)
plot(t, GyroAngle, 'LineWidth',1.2)
title('Gyrovinkel')
xlabel('Tid [s]')
ylabel('Vinkel [deg]')
grid on

subplot(4,2,2)
plot(t, y, 'b', t, r, 'r--')
title('Utgang y(k) og referanse r(k)')
legend('y(k)','r(k)')
xlabel('Tid [s]')
ylabel('Lys')
grid on

subplot(4,2,3)
plot(t, e)
title('Avvik e(k)')
xlabel('Tid [s]')
ylabel('e(k)')
grid on

subplot(4,2,4)
plot(t, u_A, t, u_B)
title('Motorpådrag u_A og u_B')
legend('u_A','u_B')
xlabel('Tid [s]')
ylabel('Pådrag')
grid on

subplot(4,2,5)
plot(t, IAE)
title('IAE')
xlabel('Tid [s]')
ylabel('IAE')
grid on

subplot(4,2,6)
plot(t, TVA, t, TVB)
title('TVA og TVB')
legend('TVA','TVB')
xlabel('Tid [s]')
ylabel('TV')
grid on

subplot(4,2,7)
plot(t, MAE)
title('MAE')
xlabel('Tid [s]')
ylabel('MAE')
grid on

subplot(4,2,8)
plot(t, Ts)
title('Samplingstid Ts')
xlabel('Tid [s]')
ylabel('Ts [s]')
grid on