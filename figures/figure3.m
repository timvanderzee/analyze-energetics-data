function[hh] = figure3(Ps, Pi)

if nargin < 2
    Pi = [];
end
    
avels = [30 60 120 240];
kkmax = 4;

cd('C:\Users\u0167448\Documents\GitHub\analyze-energetics-data\data')
load('mechanics_v2.mat', 'X', 'W', 'mTcycle')
load('metabolics.mat', 'Pmet_alt')

% take the second method
Pmet = Pmet_alt(Ps,1:8);

% compute mean power
Pav = W(1:8,Ps,1) ./ mTcycle;

% select the right stuff
Xv(:,:,1) = X(:,Ps,5); % torque
Xv(:,:,2) = Pav;
Xv(:,:,3) = Pmet';
Xv(:,:,4) = Pav./Pmet' * 100;

%% make figure
colors = lines(5);

ylabs = {'Extension torque (N\cdotm)', 'Absolute joint power (W)', 'Net metabolic rate (W)', 'Absolute efficiency (%)'};
titles = {'Knee torque',  'Mechanical work', 'Metabolic cost', 'Mechanical efficiency'};
ymax = [ 50 50 300 50];


%%


hh = figure;
jjj = 1;

% individual subjects
for k = 1:kkmax

    h(k) = subplot(2,2,k);
    ls = '.-';
    
    for kk = 1:kkmax
        yline(0,'k-')
        
        for j = 1:size(Xv,2)
            if Ps(j) == Pi
                lw = 2;
            else
                lw = .5;
            end
            
            plot(kk + [-.2 .2], abs([Xv(kk,j,k) Xv(kk+kkmax,j,k)]), ls,'color', .7*[1 1 1], 'linewidth', lw); hold on
            
            if kk < kkmax
                plot([kk + .2 kk+1-.2], abs([Xv(kk+kkmax,j,k) Xv(kk+1,j,k)]), ':','color', .8*[1 1 1], 'linewidth', lw); hold on
            end
        end
    end
    
    
    for jj = 1:2
        % subtract individual offset
        Xcor = Xv - mean(Xv,1) + mean(mean(Xv,2),1);
        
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
for i = 1:kkmax
        
    axes(h(i))
    set(h(i), 'fontsize', 6)
    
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
    xlabel('Joint velocity (deg/s)', 'fontsize', 8)
end


%% size
figure(1)
set(gcf, 'units', 'centimeters', 'position', [40 10 17 10])

end












