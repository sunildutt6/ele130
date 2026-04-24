% Fil for å lage figur som sammenligner resultat.
%   a) I utgangspunktet er linje 3 og 4 kommentert 
%   b) Kjør først linje 1 og 2
%   c) Kommenter deretter ut linje 1 og 2, kjør linje 3
%   d) Kommenter deretter ut linje 3, kjør linje 4

%clear;close all                                  % linje 1
%load('P04_Kd_001_tau_0.1.mat');farge = 'b';        % linje 2, liten Kd
%load('P04_Kd_002_tau_0.1.mat');farge = 'r';        % linje 3, litt større Kd
load('P04_Kd_002_tau_0.7.mat');farge = [0 0.6 0];  % linje 4, størst Kd

% Åpne figure nummer 1
figure(1)
set(gcf,'outerposition',[ 569   241   545   738])

subplot(3,1,1)
plot(t,r,'k--');
hold on
plot(t,y,'-','color',farge);
text(22,630,'friksjon')
grid on
ylabel('[$^{\circ}$/s]')
title('M{\aa}lt vinkelhastighet og referanse')

subplot(3,1,2)
plot(t,e,'-','color',farge);
hold on
grid on
title('Reguleringsavvik')
ylabel('[$^{\circ}$/s]')
legend('$K_d=0.01$ og $\tau_e=0.1$',...
    '$K_d=0.02$ og $\tau_e=0.1$',...
    '$K_d=0.02$ og $\tau_e=0.7$')

subplot(3,1,3)
plot(t,u_A,'-','color',farge);
hold on
yline(100, 'k:','linewidth',2,'HandleVisibility','off')
yline(-100, 'k:','linewidth',2,'HandleVisibility','off')
ylim([-50 50])
grid on
title('D-bidraget')
xlabel('Tid [sek]')
legend('$K_d=0.01$ og $\tau_e=0.1$',...
    '$K_d=0.02$ og $\tau_e=0.1$',...
    '$K_d=0.02$ og $\tau_e=0.7$')

% vurder å bruke denne
%ylim([-30 30])


