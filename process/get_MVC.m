function[] = get_MVC(Ps, datafolder, githubfolder, visualize)

names(1).fname = 'MVC_QUAD_L';
names(1).chns = 1:3;

names(2).fname = 'MVC_QUAD_R';
names(2).chns = 4:6;

names(3).fname = 'MVC_HAMS';
names(3).chns = 7:8;

names(4).fname = 'MVC_ANKLE';
names(4).chns = 9:11;

% channel names
labs = {'VL_L', 'VM_L', 'RF_L', 'VL_R', 'VM_R', 'RF_R', 'BF', 'SM', 'GL', 'GM', 'TA'};

cd(fullfile(githubfolder, 'data'))
load('MVC.mat', 'MVCs', 'Tmaxs')

for k = 1:length(names)
    
    for P = Ps
        subject_folder = fullfile(datafolder, ['P', num2str(P)]);
        cybex_folder = fullfile(subject_folder, 'cybex', 'MAT');
        
        filename = fullfile(cybex_folder, ['P', num2str(P), '_', names(k).fname, '.mat']);
        
        if exist(filename, 'file')
            
            % load file
            load(filename, 't', 'Aknee', 'Vknee', 'Tknee', 'EMG');
            fs = 1/mean(diff(t));
            
            % filter
            [b1,a1] = butter(1, 20/(.5*fs), 'high');
            
            % only select channels of interest
            EMGi = EMG(:,names(k).chns);
            
            EMGf = nan(size(EMGi));
            EMGe = nan(size(EMGi));
            
            for j = 1:size(EMGi,2)
                EMGf(:,j) = filtfilt(b1,a1, EMGi(:,j));
                %             EMGff = filtfilt(b2,a2,abs(EMGf(:,j)));
                EMGff = movmean(abs(EMGf(:,j)),500);
                EMGb = mean(EMGff(t < 1));
                EMGe(:,j) = EMGff - EMGb;
            end
            
            % noise during MVC
            if k == 1 && P == 3
                EMGe(t>60,1) = nan;
            elseif k == 2 && P == 22
                EMGe(t>6.5,1) = nan;
            end
            
            if visualize
                figure(P)
                nexttile
                set(gcf, 'name', names(k).fname)
                
                for j = 1:size(EMGi,2)
                    plot(t,EMGf(:,j)+j*5); hold on
                end
                
                for j = 1:size(EMGi,2)
                    plot(t,EMGe(:,j) + j*5, 'k-', 'linewidth', 2)
                    yline(j*5, 'k--')
                end
                
                title(strrep(names(k).fname, '_', '-'))
                xlim([0 min([max(t) 100])])
                box off
                yticks(5:5:(length(labs(names(k).chns))*5))
                yticklabels(labs(names(k).chns))
                
%                 legend(labs{names(k).chns})
            end
            
            for j = 1:size(EMGi,2)
                MVCs(P,names(k).chns(j)) = max(EMGe(:,j));
            end
            
            if k == 1
                EMGn = mean(EMGe ./ MVCs(P,names(1).chns(k)),2, 'omitnan');
                %
                istat = abs(movmean(Vknee,100)) < (.1 * 180/pi);
                irest = EMGn < .1;
                iact = EMGn > .2;
                iflex = Aknee < (.5*180/pi);
                iext = Aknee > (1*180/pi);
                
                Tmin = [mean(Tknee(irest & iflex & istat)) mean(Tknee(irest & iext & istat))];
                Tmax = [max(movmean(Tknee(iact & iflex & istat),100)) max(movmean(Tknee(iact & iext & istat),100))];
                
                Amin = [mean(Aknee(irest & iflex & istat)) mean(Aknee(irest & iext & istat))];
                Amax = [mean(Aknee(iact & iflex & istat)) mean(Aknee(iact & iext & istat))];
                
                Tmaxs(P,:) = (Tmax - Tmin) * 1000;
                
            end
        else
            disp(['Does not exist: ', filename])
        end
    end
end

% return

%% bad channels
% QUAD_L: all good
% QUAD_R p2 VL: no signal (white 4)
% HAMS p10 BF: no signal (white 5)
% ANKLE
%   - p5 GL: no signal (white 13)
%   - p6 GL: no signal (white 13)
% 
% % overrule if toe raise has higher activation
% if size(MVC,3) > 4
%     for i = 1:3
%         aMVC = max([MVC(Ps,i,4) MVC(Ps,i,5)]);
%         
%         MVC(Ps,i,4) = aMVC;
%     end
% end
% 
% % lump together
% MVCs = [MVC(:,1:3,1) MVC(:,1:3,2) MVC(:,1:2,3) MVC(:,1:3,4)];

%% remove MVCs
MVCs(2,4) = nan;
MVCs(10,7) = nan;
MVCs(5,9) = nan;
MVCs(6,9) = nan;

%% questionable channels
% QUAD_R p11 VL: too much signal (blue 4)
% HAMS p11
%   - BF: a not spiky (blue 15)
%   - SM: little signal (blue 9)
% ANKLE
%   - p1 GL: very noisy (white 13)
%   - p2 GM: very noisy (white 11)
%   - p4 TA: very noisy (white 14)
%   - p5 GM: very noisy (white 11)
%   - p6 TA: very noisy (white 14)

%% save
cd(fullfile(githubfolder, 'data'))
save('MVC.mat', 'Tmaxs', 'MVCs')
end