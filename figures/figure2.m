function [h] = figure2(Ps, Pi)

if nargin < 2
    Pi = [];
end

datafolder = 'C:\Users\u0167448\OneDrive - KU Leuven\10. Energetics\dataset'; 

Data = struct('agonist', [], 'antagonist', [],'contralateral', [], 'angle', [], 'omega',[], 'torque', [], 'length', [], ...
    'power', [], 'momarm', [], 'vel', [], 'force', [], 'muscle_power', [] );

%% lump participant data
for P = Ps

    cd(fullfile(datafolder, ['p', num2str(P)], 'cybex'))
    load(['P', num2str(P), '_cycledata.mat'], 'data', 'tlins', 'Tcycle', 'tcon')

    flds = fields(data);
    
    for j = 1:length(flds)
        Data.(flds{j})(:,:,P) = data.(flds{j}).value;
    end

    % for fascicle length, compute the delta
    Data.length(:,:,P) = Data.length(:,:,P) - mean(Data.length(:,:,P), 'all');
    
end

data.length.ylim = [-50 50];

%% plot
vars = {'omega', 'agonist', 'antagonist','contralateral', 'torque', 'length'};
vels = [30 60 120 240 -30 -60 -120 -240 0 0 240];
 
colors = lines(2);

ks = [1:4; 5:8];

kcolors = [.95 .95 1; 1 .95 .95];

for i = 1:length(vars)
    

    for k = 1:size(ks,2)

        hh(k,i) = nexttile;
        
        if i == 1
            yline(vels(k),'k--')
            yline(-vels(k),'k--')
        elseif i == 2 || i == 3 || i == 4
            yline(20,'k--')
            yline(5,'k:')
        end
    
        for jj = 1:2
            if jj == 1
                h = patch(tlins(k,[tcon(k,:) flip(tcon(k,:))]), 10*[-100 -100 100 100], [.9 .9 .9], 'linestyle', 'none'); hold on
%                 patch(tlins(k,[tecc(k,:) flip(tecc(k,:))]), 10*[-100 -100 100 100], [.95 .95 .95], 'linestyle', 'none'); hold on
            
                    plot([0 3], [0 0], 'k-'); hold on
            end

            gcolor =  colors(jj,:)+.2;
            gcolor(gcolor>1) = 1;
            
            y = Data.(vars{i})(:,ks(jj,k),Ps);
            
            patch([tlins(ks(jj,k),:) flip(tlins(ks(jj,k),:))]', [mean(y, 3, 'omitnan') + std(y, 1, 3, 'omitnan'); ...
            flip(mean(y, 3, 'omitnan')-std(y, 1, 3, 'omitnan'))], kcolors(jj,:), 'FaceAlpha', 1, 'linestyle', 'none'); hold on
        end
        
        for jj = 1:2
            
            plot(tlins(ks(jj,k),:), mean(Data.(vars{i})(:,ks(jj,k),Ps), 3, 'omitnan'), '-','color', colors(jj,:), 'linewidth', 1.5); hold on

            gcolor =  colors(jj,:)+.2;
            gcolor(gcolor>1) = 1;
            
            if ~isempty(Pi)
                plot(tlins(ks(jj,k),:), Data.(vars{i})(:,ks(jj,k),Pi), '-', 'linewidth', 1, 'color', [1 1 1]); hold on
                plot(tlins(ks(jj,k),:), Data.(vars{i})(:,ks(jj,k),Pi), '-.', 'linewidth', 1, 'color', gcolor); hold on
            end
            
            if k == 1
                ylabel([data.(vars{i}).labs, data.(vars{i}).units])
            else
                yticklabels([])
                set(gca, 'ycolor', 'none')
            end
            
            if i == 1
                title([num2str(vels(k)), ' deg/s'])
                
                if k == 1 && jj == 1
                    text(mean(tlins(k,tcon(k,:))), 100, 'Concentric', 'fontsize', 8, 'HorizontalAlignment', 'center', 'color', colors(1,:), 'FontWeight', 'bold')
                    text(mean(tlins(k,tcon(k,:))), -80, 'Eccentric', 'fontsize', 8, 'HorizontalAlignment', 'center', 'color', colors(2,:), 'FontWeight', 'bold')
      
                    text(mean(tlins(k,tcon(k,:)))*1.2, -200, 'Flexing', 'fontsize', 8, 'HorizontalAlignment', 'center')
                    text(mean(tlins(k,tcon(k,:)))*1.2, 220, 'Extending', 'fontsize', 8, 'HorizontalAlignment', 'center')
                end
                
            elseif i == length(vars)
                xlabel('Time (s)')
            end
                
            if i ~= length(vars)
                 xticklabels([])
            end
            
            ylim(data.(vars{i}).ylim)
%             xlim([0 mTcycle(ks(jj,k))])
            
            box off
        end
    end 
end

 
%%
h = figure(1);
set(h, 'units', 'normalized', 'position', [.1 .1 .3 .8])

%%
k = 0;

syms = {};
Letters = 'ABCDEF';
nums = 1:5;

for i = 1:length(nums)
    for j = 1:length(Letters)
      k = k+1;
        
        syms{k} = [Letters(j), '_', num2str(nums(i))];
    end
end

%%
set(h,'units', 'centimeters', 'position', [2 2 18 20])
AddLetters2Plots(h,syms,'HShift' , -.005, 'VShift' , -.01, 'Direction' , 'TopDown', 'Fontsize', 12)

%%
end