
       clear all; close all; clc

type = 2;

if ishandle(1), close(1); end
figure(1)

if type == 1
    Ps = [7:8, 10:15];
    
    avels = [60 120 240];
    kkmax = 3;
    
else
    Ps = 16:30;
%     Ps = [16:27, 29:30];
    Ps = [16, 18:25, 27,];
    avels = [30 60 120 240];
    kkmax = 4;
end

% extract some variables
[X, vm2] = analyze_energetics(Ps, type, [], [], [], 'joint-based');

Xcor = X - mean(X,1) + mean(mean(X,2),1);
            

%% stats
clc


id = [1 7 3];

ylims = [70 130; 50 230; 70 120];

if ishandle(4), close(4); end
figure(4)

titles = {'Agonist activation', 'Antagonist activation', 'Metabolic rate', 'Fascicle velocity'};

for i = 1:length(id)
    if isfinite(id(i))
        Y = Xcor(:,:,id(i))';
    else
        
        Y = abs(vm2)';
    end
    
    nexttile
    
    set(gca, 'fontsize', 6)
    % dPmet = [Xcor(1:kkmax,:,3) - Xcor(kkmax+1:(2*kkmax),:,3)]';


    vels = [30, 60, 120, 240];

    ids = [1:4; 5:8];

    color = lines(2);

    Yrel = Y ./ [mean(Y(:,ids(1,:)), 'omitnan') mean(Y(:,ids(1,:)), 'omitnan')] * 100;
    
%     Yreli = Y ./ [Y(:,ids(1,:)) Y(:,ids(1,:))] * 100;
    

    patch([.01 5 5 .01], [112.5 112.5 87.5 87.5], [.95 .95 .95], 'linestyle', 'none'); hold on

    for j = 2
        errorbar(1:4, mean(Yrel(:,ids(j,:)), 'omitnan'), 1.96 * std(Yrel(:,ids(j,:)), 'omitnan')/sqrt(length(Y)), 'o', ...
            'color', color(j,:), 'markerfacecolor', color(j,:)); hold on
       
%         plot(1:4, Yrel(:,ids(j,:)), '.-', 'color', [.8 .8 .8])
    
    end
    [h,p] = ttest(Yrel(:,5:8)-100)

    box off
    xlim([0 5])
    yline(100,'k-')

    ylabel('% concentric', 'fontsize', 8)
    xlabel('Joint velocity (deg/s)', 'fontsize', 8)
    xticks(1:4)
    xticklabels([30 60 120 240])
    title(titles(i), 'fontsize', 8)
    
    ylim(ylims(i,:))
end

%%
figure(4)
set(gcf, 'units', 'centimeters', 'position', [2 2 18 5])

%%
% AddLetters2Plots(gcf, 'VShift' , -.07, 'HShift' , -.07)


cd('C:\Users\u0167448\OneDrive - KU Leuven\10. Energetics\figures')
figure(4)
exportgraphics(gcf,'figure5.png')

%%

% prep
type = repmat({'Concentric'}, size(Y));
type(5:end,:) = {'Eccentric'};

P = repmat(1:9, 8, 1);
vels = repmat(repmat([30 60 120 240]', 1, 9),2,1);

%%
% t = table(Pmet(:),type(:),vels(:), P(:),...
% 'VariableNames',{'Pmet','type','v','P'});



t = table([type(1,:)'; type(5,:)'], [Y(1,:)'; Y(5,:)'],[Y(2,:)'; Y(6,:)'],...
    [Y(3,:)'; Y(7,:)'],[Y(4,:)'; Y(8,:)'], ...
    'VariableNames',{'type','v1','v2','v3','v4'});

Meas = table([1 2 3 4]','VariableNames',{'Velocities'});

rm = fitrm(t,'v1-v4~(type)','WithinDesign',Meas);

ranovatbl = ranova(rm);
disp(ranovatbl);

%% anova


