function[hh] = figure4(Ps, Pi)

cd('C:\Users\u0167448\Documents\GitHub\analyze-energetics-data\data')
load('metabolics.mat', 'Pmet_alt')
load('EMG.mat', 'mEMG')

% variables (subjects x conditions)
Xv(:,:,3) = Pmet_alt(Ps,1:8)';
Xv(:,:,1) = mean(mEMG(:,Ps,1:3),3);
Xv(:,:,2) = mean(mEMG(:,Ps,4:6),3);

% subtract individual offset
Xcor = Xv - mean(Xv,1) + mean(mean(Xv,2),1);

%% stats
clc

id = 1:3;
ids = [1:4; 5:8];
color = lines(2);

hh = figure;

titles = {'Agonist activation', 'Antagonist activation', 'Metabolic rate'};
units = {' (%)', ' (%)', ' (%)'};

Yref = squeeze(mean(Xcor(1:4,:,:),2));
Yref(:,2) = Yref(:,1);

for i = 1:length(id)
    Y = Xcor(:,:,id(i))';
    Yrel = (Y(:,ids(2,:))-Y(:,ids(1,:))) ./ Yref(:,i)' * 100;        
    
    subplot(1,3,i)    
%     patch([.01 5 5 .01], [12.5 12.5 -12.5 -12.5], [.95 .95 .95], 'linestyle', 'none'); hold on

    for j = 1
        errorbar(1:4, mean(Yrel(:,ids(j,:)), 'omitnan'), 1.96 * std(Yrel(:,ids(j,:)), 'omitnan')/sqrt(length(Y)), 'o', ...
            'color', color(2,:), 'markerfacecolor', color(2,:)); hold on
       
        errorbar(5, mean(Yrel(:,ids(j,:)), 'all', 'omitnan'), 1.96 * std(Yrel(:,ids(j,:)), 1, 'all', 'omitnan')/sqrt(numel(Yrel(:,ids(j,:)))), 'o', ...
        'color', color(1,:), 'markerfacecolor', color(1,:)); hold on
        
%         plot(1:4, Yrel(:,ids(j,:)), '.-', 'color', [.8 .8 .8])
    end
    
    
    
    set(gca, 'fontsize', 6)
    box off
    xlim([0 5])
    yline(0,'k-')

    ylabel(['Eccentric - Concentric', units{i}], 'fontsize', 8)
    xlabel('Joint velocity (deg/s)', 'fontsize', 8)
    xticks(1:4)
    xticklabels([30 60 120 240])
    title(titles(i), 'fontsize', 8)
    ylim([-50 10])
   
    
end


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


