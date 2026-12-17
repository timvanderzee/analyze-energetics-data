function[h] = figureS1(Ps)

% datafolder = 'C:\Users\u0167448\OneDrive - KU Leuven\10. Energetics\dataset';
githubfolder = 'C:\Users\u0167448\Documents\GitHub\analyze-energetics-data';

% Ps = [16, 18:25, 28, 31, 32];

cd(fullfile(githubfolder, 'data'))
load('EMG.mat', 'mEMG')

%%
labs = {'VL-L', 'VM-L', 'RF-L', 'VL-R', 'VM-R', 'RF-R', 'BF', 'SM', 'GL', 'GM', 'TA'};

f = 1;
if ishandle(f), close(f); end
ids = [1:4; 5:8];

% Ps = [16, 18:25, 27];
colors = lines(2);

id = 1:10;
titles = {'30 deg/s', '60 deg/s', '120 deg/s', '240 deg/s'};
ks(1).x = 1:3;
ks(2).x = 4:6;
ks(3).x = 7:10;

% time average
% mEMG = squeeze(mean(Data_active, 'omitnan'));

h = figure;

for i = 1:4
    
    subplot(1,4,i)
    
    
    for j = 1:2
        for P = Ps
            for k = 1:3
                
                plot(ks(k).x + (k-1) +(j-1)*.2, squeeze(mEMG(ids(j,i),P,id(ks(k).x))), 'color', [.8 .8 .8]); hold on
                plot(ks(k).x + (k-1) +(j-1)*.2, squeeze(mEMG(ids(j,i),P,id(ks(k).x))), '.', 'color', colors(j,:)+.15); hold on

            end
        end
    end
        
    for j = 1:2
        errorbar([1:3, 5:7, 9:12]+(j-1)*.2, squeeze(mean(mEMG(ids(j,i),Ps,id), 2, 'omitnan')), ...
            squeeze(std(mEMG(ids(j,i),Ps,id), 1, 2, 'omitnan')), 'o', 'color', colors(j,:), ...
            'markerfacecolor', colors(j,:), 'markersize', 4); hold on
    end
    
    box off
    yline(0,'k-')

    set(gca, 'fontsize', 6, 'xlim', [0 13], 'ylim', [-2 30], 'XTick', [1:3, 5:7, 9:12], 'XTickLabel', labs(id), ...
        'XTickLabelRotation', 90)

    title(titles(i), 'fontsize', 8)
%     xlabel('Muscles')
    
    text(.5,-1, 'Agonist', 'fontsize', 6)
    text(4.5,-1, 'Contra', 'fontsize', 6)
    text(8.5,-1, 'Antagonist', 'fontsize', 6)
    
    for k = 1:3
        plot(ks(k).x + (k-1), mean(mEMG(ids(:,i),Ps,id(ks(k).x)), 'all', 'omitnan') * ones(1, length(ks(k).x)), 'k-', 'linewidth', 1.5)
    end
    
end


%% make nice

subplot(141)
ylabel('Muscle activation (%)', 'fontsize', 8)
    
errorbar(6, 20, 1, 'o', 'color', colors(1,:), 'markerfacecolor', colors(1,:), 'markersize', 5);
errorbar(6, 18, 1, 'o', 'color', colors(2,:), 'markerfacecolor', colors(2,:), 'markersize', 5);

text(7,20, 'Concentric', 'fontsize', 6)
text(7,18, 'Eccentric', 'fontsize', 6)


set(gcf, 'units', 'centimeters', 'position', [40 10 19 5])
% AddLetters2Plots(gcf, 'VShift' , -.05, 'HShift' , -.05)



%% some numbers
clc
squeeze(mean(mEMG(ids(1,1),Ps,1:3),2))
squeeze(mean(mEMG(ids(2,1),Ps,1:3),2))

% mean(mEMG(:,Ps,4:6), 'all')
% mean(mEMG(:,Ps,[7 8 9 11]), 'all')


end







