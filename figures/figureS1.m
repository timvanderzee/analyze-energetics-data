clear all; close all; clc


cd('C:\Users\u0167448\OneDrive - KU Leuven\10. Energetics\dataset')
load('cycle_data.mat', 'tlin', 'Data_active', 'Data_passive', 'labs', 'units','ymins', 'Tcycle')

%%
labs = {'VL-L', 'VM-L', 'RF-L', 'VL-R', 'VM-R', 'RF-R', 'BF', 'SM', 'GL', 'GM', 'TA'};

f = 1;
if ishandle(f), close(f); end
ids = [1:4; 5:8];

if f == 1
    Ps = [16, 18:25, 27, 29];
else
    Ps = [17, 26, 28, 30];
end

colors = lines(2);

id = [1:9, 11];
titles = {'30 deg/s', '60 deg/s', '120 deg/s', '240 deg/s'};
ks(1).x = 1:3;
ks(2).x = 4:6;
ks(3).x = 7:10;

% time average
EMG = squeeze(mean(Data_active, 'omitnan'));

figure(f)
for i = 1:4
    
    subplot(1,4,i)
    
    
    for j = 1:2
        for P = Ps
            for k = 1:3
                
                plot(ks(k).x + (k-1) +(j-1)*.2, squeeze(EMG(ids(j,i),P,id(ks(k).x))), 'color', [.8 .8 .8]); hold on
                plot(ks(k).x + (k-1) +(j-1)*.2, squeeze(EMG(ids(j,i),P,id(ks(k).x))), '.', 'color', colors(j,:)+.15); hold on

            end
        end
    end
        
    for j = 1:2
        errorbar([1:3, 5:7, 9:12]+(j-1)*.2, squeeze(mean(EMG(ids(j,i),Ps,id), 2, 'omitnan')), ...
            squeeze(std(EMG(ids(j,i),Ps,id), 1, 2, 'omitnan')), 'o', 'color', colors(j,:), ...
            'markerfacecolor', colors(j,:), 'markersize', 4); hold on
    end
    
    box off
    yline(0,'k-')

    set(gca, 'fontsize', 6, 'xlim', [0 13], 'ylim', [-2 25], 'XTick', [1:3, 5:7, 9:12], 'XTickLabel', labs(id), ...
        'XTickLabelRotation', 90)

    title(titles(i), 'fontsize', 8)
%     xlabel('Muscles')
    
    text(.5,-1, 'Agonist', 'fontsize', 6)
    text(4.5,-1, 'Contra', 'fontsize', 6)
    text(8.5,-1, 'Antagonist', 'fontsize', 6)
    
    for k = 1:3
        plot(ks(k).x + (k-1), mean(EMG(ids(:,i),Ps,id(ks(k).x)), 'all') * ones(1, length(ks(k).x)), 'k-', 'linewidth', 1.5)
    end
    
end


%%
figure(f)

subplot(141)
ylabel('Muscle activation (%)', 'fontsize', 8)
    
text(5,20, 'Concentric', 'fontsize', 8, 'color', colors(1,:))
text(6,18, 'Eccentric', 'fontsize', 8, 'color', colors(2,:))


set(gcf, 'units', 'centimeters', 'position', [40 10 19 5])
% AddLetters2Plots(gcf, 'VShift' , -.05, 'HShift' , -.05)

cd('C:\Users\u0167448\OneDrive - KU Leuven\10. Energetics\figures')
figure(1)
exportgraphics(gcf,'figureS1.png')

%% some numbers
clc
squeeze(mean(EMG(ids(1,1),Ps,1:3),2))
squeeze(mean(EMG(ids(2,1),Ps,1:3),2))

mean(EMG(:,Ps,4:6), 'all')
mean(EMG(:,Ps,[7 8 9 11]), 'all')










