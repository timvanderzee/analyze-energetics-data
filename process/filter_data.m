function[] = filter_data(Ps, datafolder, githubfolder)

% load MVC
cd(fullfile(githubfolder, 'data'))
load('MVC.mat', 'MVCs');

% downsample factor
dsf = 4;

% pre-allocate
tmax = 365; % [s] 
N = tmax * 1000/dsf;
template = struct('Time', nan(N, 1), 'EMG', nan(N, 11), 'Angle', nan(N, 1), 'Velocity', nan(N, 1), 'Torque', nan(N, 1));
data = repmat(template, 8, 1);

for P = Ps
    disp(['Filtering data from participant: ', num2str(P)])
    
    if P < 16
        % signals
        conds = {'c60','c120','c240', 'e60','e120','e240', 'ISOM_EXT', 'ISOM_FLEX', 'STR-SHOR'};
        
    else
        % signals
        conds = {'c30', 'c60','c120','c240', 'e30', 'e60','e120','e240'};
        
    end
    
    subject_folder = fullfile(datafolder, ['P', num2str(P)]);
    
    %% Cybex files
    cybex_folder = fullfile(subject_folder, 'cybex');
    filenames = cell(1, length(conds));
    
    if isfolder(cybex_folder)
        cd(fullfile(cybex_folder,'MAT'))
        
        for i = 1:length(conds)
            files = dir(['*', conds{i}, '.mat']);
            
            if ~isempty(files)
                filenames{i} = fullfile(files.folder, files.name);
            else
                filenames{i} = [];
            end
        end
    end
    
    % velocity conditions
    for trial = 1:length(filenames)
        if ~isempty(filenames{trial})
            
            % load file
            cd(fullfile(cybex_folder,'MAT'))
            load(filenames{trial}, 'Aknee', 'Vknee', 'Tknee', 't', 'EMG');
            
            %% filter mechanics data
            % mechanics data
            MData = [Aknee Vknee Tknee];
            fs = 1/mean(diff(t));
            
            [b,a] = butter(1, 50/(.5*fs), 'low');
            
            FData = nan(size(MData));
            for ii = 1:size(MData,2)
                FData(:,ii) = filtfilt(b,a, MData(:,ii));
            end
            
            %% filter EMG
            % remove GM
            EMG(:,10) = 0;
            
            % filter
            [b1,a1] = butter(1, [20 400]/(.5*fs), 'bandpass');
            
            EMGff = nan(size(EMG));
            for ii = 1:size(EMG,2)
                EMGf = filtfilt(b1,a1, EMG(:,ii));
                EMGff(:,ii) = abs(EMGf);
            end
            
            % normalize with respect to MVC
            fEMG = EMGff ./ MVCs(P,1:size(EMG,2)) * 100;

            % noise detection
            fEMG2 = EMG ./ MVCs(P,1:size(EMG,2)) * 100;
            dEMGs = [zeros(1,size(fEMG,2)); diff(fEMG2)];
            sid = abs(dEMGs) > 300;
            
            for i = 1:size(EMG,2)
                ids = find(sid(:,i));
                ir(i) = sum(sid(:,i));
                
                if ir(i) > 10
                    
                    for j = 1:length(ids)
                        i1 = max(1, ids(j)-200);
                        i2 = min(length(EMG), ids(j)+200);
                        
                        fEMG(i1:i2,i) = nan;
                    end
                end
            end
            
            % determine net EMG relative to passive
            EMGn = nan(size(EMG));
            for ii = 1:size(EMG,2)
                
                EMGb = mean(fEMG(t < 50));
                EMGn(:,ii) = fEMG(:,ii) - EMGb;
            end
            
            %% downsample everything
            t = t(:); % make column
            data(trial).Time        = t(1:dsf:end);
            data(trial).EMG         = EMGn(1:dsf:end,:);
            data(trial).Angle       = FData(1:dsf:end,1);
            data(trial).Velocity    = FData(1:dsf:end,2);
            data(trial).Torque      = FData(1:dsf:end,3);
            
        end
    end
    
    %% Ultrasound 
    % ultrasound files
    ultrasound_folder = fullfile(subject_folder, 'ultrasound');
    US_filenames = cell(1, length(conds));

    if isfolder(ultrasound_folder)
        cd(ultrasound_folder)
        
        for i = 1:length(conds)
            files = dir(['*', conds{i}, '.mat']);
            
            if ~isempty(files)
                US_filenames{i} = fullfile(files.folder, files.name);
            else
                US_filenames{i} = [];
            end
        end
    end
    
    % ultrasound processing
    for trial = 1:length(US_filenames)
        if ~isempty(US_filenames{trial})
            
            load(US_filenames{trial}, 'FL', 'Time');
            
            data(trial).Faslen = interp1(Time, FL, data(trial).Time);
        end
        
        if P == 24 && trial == 5 % probe was moved
            data(trial).Faslen(data(trial).Time < 310) = nan;
        end
        
    end
    
end

%% save
cd(cybex_folder)
save(['P', num2str(P), '_data.mat'], 'data', 'conds');

end