clear all; close all; clc


cd('C:\Users\u0167448\OneDrive - KU Leuven\10. Energetics\dataset')
load('cycle_data.mat', 'tlin', 'Data_active', 'labs', 'units','ymins', 'Tcycle')

%%

id = [1 2 3 4 5 6;
      2 3 4 6 7 8];

  close all

for i = 1:6
    figure(1)

  	nexttile
    plot(tlin, Data_active(:,id(1,i),13,14)); hold on
    plot(tlin, Data_active(:,id(2,i),18,14)); hold on
    ylim([0 100])
end
