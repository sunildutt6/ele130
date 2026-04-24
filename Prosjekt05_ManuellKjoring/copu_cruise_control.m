%==========================================================================
% CRUISEKONTROLL – LEGO EV3
% Hver motor har sin egen turtallsregulator
%==========================================================================

clear; close all; clc

online = true;
plotting = true;

ref_speed = 100;     % ønsket hastighet [deg/s]
r = 2.8;             % hjulradius [cm]
run_time = 30;       % kjøretid [s]

% PID-parametre
Kp = 0.08;
Ki = 0.35;
Kd = 0.02;
tau_e = 0.25;

I_max = 100;
I_min = -100;

if online
    mylego = legoev3('USB');

    motorA = motor(mylego,'A');
    motorB = motor(mylego,'B');

    resetRotation(motorA);
    resetRotation(motorB);
else
    error("Offline-modus ikke implementert.");
end

% Initialverdier
k = 0;
t_prev = 0;

x1A_f = 0; x1B_f = 0;
x2A = 0;   x2B = 0;

IA = 0; IB = 0;
eA_old = 0; eB_old = 0;

eA_f = 0; eB_f = 0;
eA_f_old = 0; eB_f_old = 0;

fig1 = figure;

while true

    k = k + 1;

    if k == 1
        tic;
        t(k) = 0;
    else
        t(k) = toc;
    end

    if t(k) >= run_time
        break
    end

    Ts = t(k) - t_prev;
    t_prev = t(k);

    if Ts <= 0
        Ts = 0.01;
    end

    %--------------------------------------------------------------
    % Målinger
    %--------------------------------------------------------------
    posA(k) = double(readRotation(motorA));
    posB(k) = double(readRotation(motorB));

    if k == 1
        x1A_f = posA(k);
        x1B_f = posB(k);

        x1A_f_prev = x1A_f;
        x1B_f_prev = x1B_f;

        x2A(k) = 0;
        x2B(k) = 0;
    else
        alpha_pos = 1 - exp(-Ts/0.2);

        x1A_f = (1-alpha_pos)*x1A_f + alpha_pos*posA(k);
        x1B_f = (1-alpha_pos)*x1B_f + alpha_pos*posB(k);

        x2A(k) = (x1A_f - x1A_f_prev)/Ts;
        x2B(k) = (x1B_f - x1B_f_prev)/Ts;

        x1A_f_prev = x1A_f;
        x1B_f_prev = x1B_f;
    end

    % Robotens gjennomsnittshastighet i cm/s
    vA_cm_s(k) = x2A(k) * pi/180 * r;
    vB_cm_s(k) = x2B(k) * pi/180 * r;
    v_robot_cm_s(k) = (vA_cm_s(k) + vB_cm_s(k))/2;

    %--------------------------------------------------------------
    % PID-regulator motor A
    %--------------------------------------------------------------
    eA = ref_speed - x2A(k);

    PA = Kp * eA;

    IA = IA + Ki * Ts * (eA + eA_old)/2;
    IA = max(min(IA, I_max), I_min);

    alpha_e = 1 - exp(-Ts/tau_e);
    eA_f = (1-alpha_e)*eA_f + alpha_e*eA;

    DA = Kd * (eA_f - eA_f_old)/Ts;
    eA_f_old = eA_f;

    uA = PA + IA + DA;
    uA = max(min(uA, 100), -100);

    %--------------------------------------------------------------
    % PID-regulator motor B
    %--------------------------------------------------------------
    eB = ref_speed - x2B(k);

    PB = Kp * eB;

    IB = IB + Ki * Ts * (eB + eB_old)/2;
    IB = max(min(IB, I_max), I_min);

    eB_f = (1-alpha_e)*eB_f + alpha_e*eB;

    DB = Kd * (eB_f - eB_f_old)/Ts;
    eB_f_old = eB_f;

    uB = PB + IB + DB;
    uB = max(min(uB, 100), -100);

    %--------------------------------------------------------------
    % Sett motorpådrag
    %--------------------------------------------------------------
    motorA.Speed = uA;
    motorB.Speed = uB;

    start(motorA);
    start(motorB);

    % Logg data
    uA_log(k) = uA;
    uB_log(k) = uB;

    eA_log(k) = eA;
    eB_log(k) = eB;

    PA_log(k) = PA; IA_log(k) = IA; DA_log(k) = DA;
    PB_log(k) = PB; IB_log(k) = IB; DB_log(k) = DB;

    eA_old = eA;
    eB_old = eB;

    %--------------------------------------------------------------
    % Plotting
    %--------------------------------------------------------------
    if plotting
        figure(fig1)

        subplot(3,1,1)
        plot(t(1:k), x2A(1:k), 'b', ...
             t(1:k), x2B(1:k), 'g', ...
             t(1:k), ref_speed*ones(1,k), 'r--')
        ylabel('Hastighet [deg/s]')
        title('Cruisekontroll - turtall')
        legend('Motor A','Motor B','Referanse')
        grid on

        subplot(3,1,2)
        plot(t(1:k), v_robot_cm_s(1:k), 'k')
        ylabel('Hastighet [cm/s]')
        title('Robotens hastighet')
        grid on

        subplot(3,1,3)
        plot(t(1:k), uA_log(1:k), 'b', ...
             t(1:k), uB_log(1:k), 'g')
        ylabel('Pådrag')
        xlabel('Tid [s]')
        title('Motorpådrag')
        legend('u_A','u_B')
        grid on

        drawnow
    end
end

stop(motorA);
stop(motorB);

%==========================================================================
% LAGRE DATA
%==========================================================================

filnavn = sprintf('cruise_PID_Kp_%g_Ki_%g_Kd_%g_ref_%g.mat', ...
                  Kp, Ki, Kd, ref_speed);



disp(['Data lagret i filen: ', filnavn]);