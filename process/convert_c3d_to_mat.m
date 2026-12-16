function[] = convert_c3d_to_mat(Ps, datafolder, githubfolder)

fs = 1000;
dt = 1/fs;

for i = 1:11 % max number of EMG channels
    SOIs{i} = 'Voltage.x';
end

% electrode numbers
cd(fullfile(githubfolder, 'data'))
load('enums.mat', 'enums');

%% Loop over participants
for P = Ps
    
    disp(['Converting data from participant: ', num2str(P)])
    
    % select correct EMG channels
    EMGchannels = enums(P,1:11);
    
    % need to recreate each iteration
    signals_of_interest = [SOIs, {'Angle.Angle', 'Angular Velocity.Angular Velocity', 'Torque.Torque'}];
    
    %% Find cybex files
    subject_folder = fullfile(datafolder, ['P', num2str(P)]);
    cybex_folder = fullfile(subject_folder, 'cybex');
    cd(cybex_folder)
    
    files = dir('*.c3d');

    %% Loop over conditions
    % velocity conditions
    for trial = 1:length(files)

            c3ddata = ezc3dRead(files(trial).name);
            
            % Check available analog channels
            analogLabels = c3ddata.parameters.ANALOG.LABELS.DATA;
            
            % Read analog data
            analogData = c3ddata.data.analogs;  % [samples × channels]
            
            for ii = 1:length(EMGchannels)
                
                num = num2str(EMGchannels(ii));
                
                signals_of_interest{ii}(9) = num(1);
                
                if length(num) > 1
                    signals_of_interest{ii}(10) = num(2);
                end
                
                id = nan(1,length(signals_of_interest));
                
                for i = 1:length(signals_of_interest)
                    for j = 1:length(analogLabels)
                        if strcmp(analogLabels{j}, signals_of_interest(i))
                            id(i) = j;
                        end
                    end
                end
            end
            
            N = length(analogData);
            t = 0:dt:(N-1)*dt;
            
            EMG    = analogData(:,id(1:length(EMGchannels)));
            Aknee  = analogData(:,id(length(EMGchannels)+1)) * 180/pi;
            Vknee  = analogData(:,id(length(EMGchannels)+2)) * -180/pi;
            Tknee  = analogData(:,id(length(EMGchannels)+3)) * 1000;
            
            % save
            if ~isfolder(fullfile(cybex_folder,'MAT'))
                mkdir(fullfile(cybex_folder,'MAT'))
            end
            
            save(fullfile(cybex_folder,'MAT', strrep(files(trial).name, '.c3d', '.mat')), 't', 'EMG', 'Aknee', 'Vknee', 'Tknee');
             
    end
end
end

