function[hh] = figure4(Ps, Pi)

cd('C:\Users\u0167448\Documents\GitHub\analyze-energetics-data\data')
load('metabolics.mat', 'Pmet_alt')
load('EMG.mat', 'mEMG')

% variables (subjects x conditions)
Xv(:,:,1) = mean(mEMG(:,Ps,1:3),3, 'omitnan');
Xv(:,:,2) = mean(mEMG(:,Ps,4:6),3, 'omitnan');
Xv(:,:,3) = mean(mEMG(:,Ps,7:9),3, 'omitnan');
Xv(:,:,4) = Pmet_alt(Ps,1:8)';

% subtract individual offset
Xcor = Xv - mean(Xv,1, 'omitnan') + mean(mean(Xv,2, 'omitnan'),1, 'omitnan');

%% stats
clc

ids = [1:4; 5:8];
color = copper(3);

hh = figure;

titles = {'Muscle activation', 'Metabolic cost'};
units = {' (%)', ' (%)'};

Yref = squeeze(mean(Xcor(1:4,:,:),2));
Yref(:,2) = Yref(:,1);
Yref(:,3) = Yref(:,1);

colors = [color(1,:); color(2,:); color(3,:); color(1,:)];
delta = [-.15 0 .15 0];

for i = 1:size(Xv,3)
    Y = Xcor(:,:,i)';
    Yrel = (Y(:,ids(2,:))-Y(:,ids(1,:))) ./ Yref(:,i)' * 100;        
    
    if i < 4
        subplot(121)
    else
        subplot(122)
    end

    % plot
    if i == 1 || i == 4
        patch([4.5 5.5 5.5 4.5], [-50 -50 10 10], [.85 .85 .85], 'linestyle', 'none'); hold on
        text(5, 5, 'Average', 'fontsize', 6, 'HorizontalAlignment', 'center')
        plot([0 5.5], [0 0], 'k-'); hold on
    end
    
    errorbar((1:4) + delta(i), mean(Yrel, 'omitnan'), 1.96 * std(Yrel, 'omitnan')/sqrt(length(Y)), 'o', ...
        'color', colors(i,:), 'markerfacecolor', colors(i,:)); hold on

    errorbar(5 + delta(i), mean(Yrel, 'all', 'omitnan'), 1.96 * std(Yrel, 1, 'all', 'omitnan') / sqrt(numel(Yrel)), 'o', ...
      'color', colors(i,:), 'markerfacecolor', [1 1 1]); hold on

%         plot(1:4, Yrel(:,ids(j,:)), '.-', 'color', [.8 .8 .8])

end

%% make nice
for i = 1:2
    subplot(1,2,i)
    set(gca, 'fontsize', 6)
    box off
    xlim([.5 5.5])
    ylabel(['Eccentric - Concentric', units{i}], 'fontsize', 8)
    xlabel('Joint velocity (deg/s)', 'fontsize', 8)
    xticks(1:4)
    xticklabels([30 60 120 240])
    title(titles(i), 'fontsize', 8)
    ylim([-50 10])
 
end

subplot(121)
errorbar(0.75, -30, 2, 'o', 'color', colors(1,:), 'markerfacecolor', colors(1,:));
errorbar(0.75, -35, 2, 'o', 'color', colors(2,:), 'markerfacecolor', colors(2,:));
errorbar(0.75, -40, 2, 'o', 'color', colors(3,:), 'markerfacecolor', colors(3,:));

text(1, -30, 'Agonist', 'fontsize', 6)
text(1, -35, 'Contralateral', 'fontsize', 6)
text(1, -40, 'Antagonist', 'fontsize', 6)

set(gcf, 'units', 'centimeters', 'position', [2 2 18 5])

% % prep
% type = repmat({'Concentric'}, size(Y));
% type(5:end,:) = {'Eccentric'};
% 
% P = repmat(1:9, 8, 1);
% vels = repmat(repmat([30 60 120 240]', 1, 9),2,1);
% 
% %%
% % t = table(Pmet(:),type(:),vels(:), P(:),...
% % 'VariableNames',{'Pmet','type','v','P'});
% 
% 
% 
% t = table([type(1,:)'; type(5,:)'], [Y(1,:)'; Y(5,:)'],[Y(2,:)'; Y(6,:)'],...
%     [Y(3,:)'; Y(7,:)'],[Y(4,:)'; Y(8,:)'], ...
%     'VariableNames',{'type','v1','v2','v3','v4'});
% 
% Meas = table([1 2 3 4]','VariableNames',{'Velocities'});
% 
% rm = fitrm(t,'v1-v4~(type)','WithinDesign',Meas);
% 
% ranovatbl = ranova(rm);
% disp(ranovatbl);
% 
% %% anova

end


