function[hh] = figure5(Ps, Pi)


% Ps = [16, 18:25, 27];

cd('C:\Users\u0167448\Documents\GitHub\analyze-energetics-data\data')
load(['mechanics_v2.mat'], 'Wm', 'mTcycle', 'vm', 'X', 'W', 'Ts')
load('metabolics.mat', 'Pmet_alt')

% activation
Act = X(:,Ps,1);

% take the second method
Pmet = Pmet_alt(Ps,1:8);

% compute mean power
Pav = Wm(1:8,Ps,1) ./ mTcycle;

% select the right stuff
vars(:,:,1) = Pmet'./Act;
vars(:,:,2) = Pav./Pmet' * 100;
vm2 = vm(Ps,:)';

% figure(1)
% [vars, vm2] = analyze_energetics(Ps, 2, [], [], 1, 'muscle-based');

%% subplot 1: velocity plot
% Pi = [];
clc

color = lines(2);
hh = figure;

% variables
vids = [1 1 2];
ids = [1:4; 5:8];

vels = [30 60 120 240];
signs = [-1 1; 1 1; 1 -1];
kkmax = 4;

vm = abs(vm2);

for k = 1:length(vids)
    
    if k == 1 % velocity
        Y = vm2;
        
    else % other
        Y = vars(:,:,vids(k));
    end
    
    
    subplot(1,length(vids),k)
    set(gca, 'fontsize', 6)
    
    for kk = 1:kkmax % velocities
        for i = 1:size(Y,2) % participants
            if k == 1
                X = repmat(kk + [-.2 .2]', 1,11);
                Xs = [(1:kkmax) (1:kkmax)]' -.15 + [0 0 0 0 .3 .3 .3 .3]';
            else
                X = [vm(ids(1,kk),:); vm(ids(2,kk),:)];
                Xs = mean(vm(:,:),2, 'omitnan');
            end
            
            if Ps(i) == Pi
                lw = 2;
            else
                lw = 1;
            end
            
            plot(X(:,i), [signs(k,1)*Y(ids(1,kk),i) signs(k,2)*Y(ids(2,kk),i)], '.-', 'color', [.8 .8 .8], 'linewidth', lw); hold on

            % dots
            for j = 1:2
                plot(X(j,i), signs(k,j)*Y(ids(j,kk),i), '.', 'color', color(j,:)); hold on
            end
        end
        
        plot(mean(X,2, 'omitnan'), [signs(k,1)*mean(Y(ids(1,kk),:),2, 'omitnan') signs(k,2)*mean(Y(ids(2,kk),:),2, 'omitnan')], 'k:')
        for j = 1:2
            errorbar(Xs(ids(j,:)), signs(k,j)*mean(Y(ids(j,:),:),2, 'omitnan'), std(Y(ids(j,:),:),1,2, 'omitnan'), ...
                'o', 'markerfacecolor', color(j,:), 'color', color(j,:), 'markersize', 5); hold on
        end
        
    end
    
end

%% make nice
ylabels = {'Fascicle velocity (mm/s)', 'Norm. metabolic rate (W/%MVC)', 'Abs. fascicle efficiency (%)'};
xlabels = {'Joint velocity (deg/s)', 'Abs. fascicle velocity (mm/s)', 'Abs. fascicle velocity (mm/s)'};
titles = {'Fascicle velocity', 'Activation-normalized cost', 'Fascicle efficiency'};

ylims = [0 200; 0 50; 0 100];
ylims(:,1) = -ylims(:,2)/30;

for i = 1:(length(vids))
    subplot(1,length(vids),i)
    
    set(gca, 'YLim', ylims(i,:))
    

    box off
    yline(0,'k-')
    
    if i == 1
        xlim([0 5])
        xticks(1:4)
        xticklabels(vels)
        ymaxs = get(gca, 'YLim');

        errorbar(1, ymaxs(2)*.75, 5, 'o', 'color', color(1,:), 'markerfacecolor', color(1,:), 'markersize', 5)
        errorbar(1, ymaxs(2)*.85, 5, 'o', 'color', color(2,:), 'markerfacecolor', color(2,:), 'markersize', 5)
        
        text(1.5, ymaxs(2)*.75, 'Concentric', 'fontsize', 6)
        text(1.5, ymaxs(2)*.85, 'Eccentric', 'fontsize', 6)

    else
        xticks(0:50:200)
    end
    
    set(gca, 'fontsize', 6)
    ylabel(ylabels{i}, 'fontsize', 8)
    xlabel(xlabels{i}, 'fontsize', 8)
    title(titles{i}, 'fontsize', 8)
end
%%
clc
figure(1)
set(gcf, 'units', 'centimeters',  'position', [2 2 18 7])
end

% pause(1)
% AddLetters2Plots(gcf, 'VShift' , -.06, 'HShift' , -.06)

%%
% cd('C:\Users\u0167448\OneDrive - KU Leuven\10. Energetics\figures')
% figure(1)
% exportgraphics(gcf,'figure4.png')