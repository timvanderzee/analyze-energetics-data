function[] = analyze_EMG(Ps, githubfolder, datafolder, visualize)

% load
cd(fullfile(githubfolder, 'data'))
load('EMG.mat', 'Act')

labs = {'VL-L', 'VM-L', 'RF-L', 'VL-R', 'VM-R', 'RF-R', 'BF', 'SM', 'GL', 'GM', 'TA'};
id = [1:9, 11];

for P = Ps
    disp(['Getting average activation from participant: ', num2str(P)])

    
    subject_folder = fullfile(datafolder, ['P', num2str(P)]);
    cybex_folder = fullfile(subject_folder, 'cybex');
    
    if isfolder(cybex_folder)
        cd(cybex_folder)
        
        load(['P', num2str(P), '_data.mat'], 'data', 'conds')

        for j = 1:length(data)
            
           
            
            id1 = data(j).Time < 45;
            id2 = data(j).Time > 60;
            
            Act(j,P,:) = mean(data(j).EMG(id2,id), 'omitnan') - mean(data(j).EMG(id1,id), 'omitnan');
 
%              figure(j)
%             for k = 1:10
%                 subplot(2,5,k)
%                 plot(data(j).Time, data(j).EMG(:,id(k))/10); hold on
%                 plot([60 360], ones(1,2)*Act_active(j,P,k), 'k-', 'linewidth', 2)
%                 plot([0 45], ones(1,2)*Act_passive(j,P,k), 'r-', 'linewidth', 2)
%                 ylim([-5 30])
%                 title(labs(id(k)))
%                 box off
%             end     
        end
    end
end

%%
Y = Act;

% cross-talk
Y(:,31,7) = nan;
Y(:,28,7) = nan;

if visualize
%     Ps = 16:32;
    % Pi = [16, 18:25, 27, 31, 32];
    Pi = [16, 18:25, 28, 31, 32];
    color = lines(1);

    clc
    figure(1)
    for j = 1:10

        subplot(2,5,j)
        errorbar(Ps, mean(Y(:,Ps,j)), std(Y(:,Ps,j)), 'o', 'markerfacecolor', color(1,:)); hold on
        plot(Ps, Y(:,Ps,j), '.');
        title(labs(id(j)))
        box off
        xlabel('Participant')
    %     ylim([0 25])


        for i = 1:length(Ps)
            if sum(Pi == Ps(i)) > 0
                c = 'g-';
            else
                c = 'r-';
            end

            plot([Ps(i) Ps(i)], [0 mean(Y(:,Ps(i),j))], c, 'linewidth', 1.5)  
        end

        yline(0,'k-')
        yline(5,'r--', 'linewidth', 1.5)

        xticks(Ps)
        grid on
        xlim([15.5 32.5])

    end
end

%% save
cd(fullfile(githubfolder, 'data'))
mEMG = Y;

save('EMG.mat', 'mEMG', 'Act')
    


end
