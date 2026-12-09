function[h] = figure3(Ps)

type = 2;

if ishandle(1), close(1); end
figure(1)

if type == 1
%     Ps = [7:8, 10:15];
    
    avels = [60 120 240];
    kkmax = 3;
    
else
%     Ps = 16:30;
%     Ps = [16, 18:25, 27];
    
    avels = [30 60 120 240];
    kkmax = 4;
end

% extract some variables
[X, vm2] = analyze_energetics(Ps, type, [], [], 1, 'joint-based');

%% make figure
close all

colors = lines(5);

ylabs = {'Extension torque (N\cdotm)', 'Absolute joint power (W)', 'Net metabolic rate (W)', 'Absolute efficiency (%)'};
titles = {'Knee torque',  'Mechanical work', 'Metabolic cost', 'Mechanical efficiency'};
ymax = [ 50 50 300 50];

Pi = [];

signs = [1 -1.02];
syms = '+-';
fs = [6 8];

%%


figure(1)
jjj = 1;

if jjj == 1 % activation and torque
    xid = [2 5 3 6];
end

ii = 0;

% individual subjects
for i = 1:length(xid)
    
    k = xid(i);
    
    ii = ii+1;
    h(jjj,ii) = nexttile;
    ls = '.-';
    
    for kk = 1:kkmax
        yline(0,'k-')
        
        for j = 1:size(X,2)
            if Ps(j) == Pi
                lw = 2;
            else
                lw = .5;
            end
            
            plot(kk + [-.2 .2], abs([X(kk,j,k) X(kk+kkmax,j,k)]), ls,'color', .7*[1 1 1], 'linewidth', lw); hold on
            
            if kk < kkmax
                plot([kk + .2 kk+1-.2], abs([X(kk+kkmax,j,k) X(kk+1,j,k)]), ':','color', .8*[1 1 1], 'linewidth', lw); hold on
            end
        end
    end
    
    
    for jj = 1:2
        % subtract individual offset
        Xcor = X - mean(X,1) + mean(mean(X,2),1);
        
        if jj == 1
            Y = Xcor(1:kkmax,:,:);
        else
            Y = Xcor(kkmax+1:(2*kkmax),:,:);
        end
        
        fcolor = colors(jj,:);
        
        % plot!
        errorbar((1:kkmax) -.15 + (jj-1)*.3, abs(mean(Y(:,:,k),2, 'omitnan')), std(Y(:,:,k),1,2, 'omitnan'), ...
            'o', 'color', colors(jj,:), 'markerfacecolor', fcolor, 'linewidth', .7, 'markersize', 5); hold on
    end
    
    % make weird bars go away
    %                 plot((1:kkmax) -.15 + (jj-1)*.3, mean(Y(:,:,k),2, 'omitnan'), 'o', 'color', colors(jj,:), 'markerfacecolor', fcolor, 'linewidth', .7, 'markersize', 5); hold on
    
end



%% make nice
ii = 0;

for i = 1:length(xid)
        
    axes(h(jjj,i))
    set(gca, 'fontsize', 6)
    
    if k == 1
        text(2.5, ymax(i)*.9, 'Concentric', 'color', colors(1,:), 'fontsize', 8, 'HorizontalAlignment', 'center')
        text(3.5, ymax(i)*.8, 'Eccentric', 'color', colors(2,:), 'fontsize', 8, 'HorizontalAlignment', 'center')
    end
    
    
    % make nice
    box off
    xticks(1:kkmax)
    xticklabels(avels)
    ylabel(ylabs{i}, 'fontsize', 8)
    title(titles{i}, 'fontsize', 8)
    ylim([0 ymax(i)])
    
    
    xlim([.5 kkmax+.5])
    
%     if i < 3
%        xticklabels([])
%        xlabel('')
%     else
       xlabel('Joint velocity (deg/s)', 'fontsize', 8)
%     end
end




%% labels panel A
axes(h(1,1))


%%
figure(1)
set(gcf, 'units', 'centimeters', 'position', [2 2 19 5])
% AddLetters2Plots(gcf, 'VShift' , -.12, 'HShift' , -.05)

%%
% dPmet = Xcor(1:4,:,3)-Xcor(5:8,:,3)

cd('C:\Users\u0167448\OneDrive - KU Leuven\10. Energetics\figures')
figure(1)
exportgraphics(gcf,'figure3.png')















