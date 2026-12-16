clear all; close all; clc

% Ps = [16, 18:25, 27, 31, 32];
Ps = [16, 18:25, 28, 31, 32];

%% figure 2: average time-series
close all
clc

h2 = figure2(Ps, []);

cd('C:\Users\u0167448\OneDrive - KU Leuven\10. Energetics\figures')
exportgraphics(h2,'figure2.png')

%% figure 3: average muscle activation
close all
clc

h3 = figureS1(Ps);

cd('C:\Users\u0167448\OneDrive - KU Leuven\10. Energetics\figures')
exportgraphics(h3,'figure3.png')

%% figure 4: torque, power, metabolic rate, efficiency
close all
clc
% Ps = [16, 18:25, 27];
h4 = figure3(Ps, []);

cd('C:\Users\u0167448\OneDrive - KU Leuven\10. Energetics\figures')
figure(1)
exportgraphics(h4,'figure4.png')

%% figure 5: relative differences
close all
clc
h4 = figure4(Ps, []);

cd('C:\Users\u0167448\OneDrive - KU Leuven\10. Energetics\figures')
figure(1)
% exportgraphics(gcf,'figure5.png')
