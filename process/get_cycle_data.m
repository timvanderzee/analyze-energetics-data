function[] = get_cycle_data(Ps, datafolder, visualize, trials)

colors = lines(8);

labs = {'VL_L', 'VM_L', 'RF_L', 'VL_R', 'VM_R', 'RF_R', 'BF', 'SM', 'GL', 'GM', 'TA'};

for i = 1:11 % max number of EMG channels
    units{i} = ' (%)';
    ymins(i) = -5;
    ymaxs(i) = 50;
end

labs = [labs, {'Angle', 'Velocity','Torque', 'Length'}];
units = [units, {' (deg)', ' (deg/s)', ' (N-m)', ' (mm)'}];

ymins = [ymins, 0 -300 -50 50];
ymaxs = [ymaxs, 70 300 100 200];

%% Load gravity and MVC
load('gravity.mat', 'As');

%% Load existing data
cd(datafolder)
K = 1000;
%
% if exist('cycle_data.mat', 'file')
%     load('cycle_data.mat', 'tlin', 'Data_active', 'Data_passive', 'Tcycle')
% else
%     % pre-allocate
%     N = 9;
%     M = 15;
%
%     Data_active      = nan(K, N, M, 14);
%     Data_passive     = nan(K, N, M, 14);
% end

%% Process
th = 20; % velocity threshold

func = @(a, x) a*x(:);
fcost = @(a,x,y) sum((y(:) - func(a,x(:))).^2, 'omitnan');

for P = Ps
    disp(['Getting cycle data from participant: ', num2str(P)])

    if P < 16
        smps = [1 1 1 -1 -1 -1 0 0 1];
    else
        smps = [1 1 1 1 -1 -1 -1 -1];
    end
    
    subject_folder = fullfile(datafolder, ['P', num2str(P)]);
    cybex_folder = fullfile(subject_folder, 'cybex');
    
    if isfolder(cybex_folder)
        cd(cybex_folder)
        
        load(['P', num2str(P), '_data.mat'], 'data', 'conds')
        
        % pre-allocate
        Data_active = nan(1000, 8, 15);
        Data_passive = nan(1000, 8, 15);
        
        for trial = trials
            % correct for gravity
            data(trial).Torque =  data(trial).Torque - (As(P,1)*cosd( data(trial).Angle-As(P,2)) + As(P,3));
            
            
            Data = [data(trial).EMG data(trial).Angle data(trial).Velocity data(trial).Torque];
            
            if isfield(data, 'Faslen') && ~isempty(data(trial).Faslen)
                Data(:,end+1) = data(trial).Faslen;
            end
            
            %% correct for inertia
            % only this one because wrong passive trial
            if P == 11 && trial == 4
                
                Time = data(trial).Time;
                Vel = Data(:,end-1);
                Tor = Data(:, end);
                Acc = -grad5(Vel, mean(diff(Time)));
                fs = 1./mean(diff(Time));
                
                % determine inertia
                idp = data(trial).Time < 45;
                
                [X, lags]= xcorr(Acc(idp), Tor(idp)*100);
                [~, maxid] = max(X);
                tds = lags(maxid) / fs;
                
                acc_shift = interp1(Time-tds, Acc, Time);
                
                % find inertia
                I = fminsearch(@(a) fcost(a, acc_shift(idp), Tor(idp)), 1/100);
                
                % correct the torque
                Data(:,end) = Data(:,end) - func(I, acc_shift);
            end
            
            ks = trial;
            
            %% get locs
            if ~strcmp(conds{trial}(1), 'I')
                [b,a] = butter(2, .05);
                
                Vel = filtfilt(b,a,data(trial).Velocity * smps(trial));
                
                id = 1;
                i = 0;
                ids = [];
                
                while id < length(Vel)
                    %             for i = 1:10
                    
                    id1 = find(Vel(id:end) > th, 1) + id - 1; % start of movement
                    id = find(Vel(id1:end) < th, 1) + id1; % end of movement
                    
                    i = i+1;
                    
                    if ~isempty(id)
                        ids(i) = id;
                    else
                        break
                    end
                    
                end
            end
            
            fs = 1./mean(diff(data(trial).Time));
            
            %             locs = ids;
            locs = ids + round(fs * .5/.374);
            
            %% calc per cycle
            t = data(trial).Time;
            
            if ~strcmp(conds{trial}(1), 'I')
                Ts = t(locs(2:end-1));
            else
                Ts = (1/.374):(1/.374):max(t);
            end
            
            Ts = Ts(Ts<350);
            
            Tcycle(ks,P) = median(diff(Ts));
            tlin = linspace(0,Tcycle(ks,P), K);
            
            activeData = nan(length(tlin), length(Ts)-1, size(Data,2));
            passiveData = nan(length(tlin), length(Ts)-1, size(Data,2));
            
            if P == 4 && trial == 2
                tmax = 280;
            else
                tmax = 350;
            end
            
            for i = 1:size(Data,2)
                for k = 1:length(Ts)-1
                    ids = t > Ts(k) & t < Ts(k+1);
                    
                    % normalized time
                    tau  = (t(ids) - t(find(ids,1))) / (t(find(ids,1, 'last')) - t(find(ids,1, 'first')));
                    
                    if Ts(k) < 45
                        passiveData(:,k,i) = interp1(tau, Data(ids,i), linspace(0,1,length(tlin)));
                        
                    elseif Ts(k) > 90 && Ts(k) < tmax
                        activeData(:,k,i) = interp1(tau, Data(ids,i), linspace(0,1,length(tlin)));
                        
                    end
                    
                end
            end
            
            %% compute average terms
            for i = 1:size(activeData, 3)
                Data_active(:,ks, i)  = mean(activeData(:,:,i), 2, 'omitnan');
                Data_passive(:,ks, i)  = mean(passiveData(:,:,i), 2, 'omitnan');
            end
            
            % for EMGs, subtract passive (again)
            passive_EMG = mean(Data_passive(:,ks,1:11),1, 'omitnan');
            Data_passive(:,ks,1:11) = Data_passive(:,ks,1:11) - passive_EMG;
            Data_active(:,ks,1:11) = Data_active(:,ks,1:11) - passive_EMG;
            
            %% correct active torque
            if ~strcmp(conds{trial}(1), 'I') && ~(P == 11 && trial == 4)
                fs = 1./mean(diff(tlin));
                
                [X, lags]= xcorr(Data_active(:,ks, 13), Data_passive(:,ks, 13));
                [~, maxid] = max(X);
                tds = lags(maxid) / fs;
                
                % shift the passive
                for i = 1:size(activeData, 3)
                    Data_passive(:,ks, i) = interp1(tlin+tds, Data_passive(:,ks,i), tlin)';
                end
                
                if abs(tds) > .05
                    keyboard
                end
                
                % correct torque
                activeData(:,:,14) = activeData(:,:,14) - Data_passive(:,ks, 14);
                Data_active(:,ks, 14)  = mean(activeData(:,:,14), 2, 'omitnan');
            end
            
            %% plot per cycle
            if visualize
                
                figure(trial + (P-1)*10)
                
                for i = 1:size(Data,2)
                    
                    
                    set(gcf, 'Name', conds{trial})
                    nexttile
                    
                    plot(tlin, activeData(:,:,i), 'color', [.8 .8 1]); hold on
                    plot(tlin, passiveData(:,:,i), 'color', [1 .8 .8]); hold on
                    
                    plot(tlin, Data_active(:,ks, i), '-', 'linewidth', 2, 'color', colors(1,:)); hold on
                    plot(tlin, Data_passive(:,ks, i), '-', 'linewidth', 2, 'color', colors(2,:)); hold on
                    
                    title(labs{i})
                    ylabel([labs{i}, units{i}])
                    yline(0,'k--')
                    box off
                    
                    ylim([ymins(i) ymaxs(i)])
                    
                    xlim([0 Tcycle(ks,P)])
                end
                
                %                     plot(tlin, Pmean, 'k--')
                xlabel('Time (s)')
                
            end
            
            
            % make figure nice
            if visualize
                for i = 1:(trial-1)
                    
                    figure(i + (P-1)*10)
                    set(gcf, 'units', 'normalized', 'position', [.2 .2 .3 .6])
                    
                    
                end
            end
        end
        
    else
        disp('Could not find folder')
    end
    
    
    if length(trials) > 1
        %% exclude some data
        
        
        % Data_active(:,:,2:6,9) = nan;       % GL quality bad
        % Data_active(:,:,[7 10],11) = nan;   % TA quality bad
        % Data_active(:,:,11,8) = nan;        % SM quality bad
        
        if P == 31
            Data_active(:,:,7) = nan;        % BF cross-talk
        end
        
        %% compute time vector
        % compute mean tlin from mean Tcycle
        % Tcycle(Tcycle == 0) = nan;
        % mTcycle = mean(Tcycle(1:8,Ps),2, 'omitnan');
        
        tlins = nan(9, size(Data_active,1));
        for k = 1:8
            tlins(k,:) = linspace(0,Tcycle(k,P), size(Data_active,1));
        end
        
        
        %% create data struct
        clear data
        data.agonist.value = mean(Data_active(:,:,1:3), 3, 'omitnan'); % agonist
        data.agonist.units = ' (%)';
        data.agonist.ylim = [-5 35];
        data.agonist.labs = 'Agonist act.';
        
        data.antagonist.value = mean(Data_active(:,:,7:9), 3, 'omitnan'); % antagonist
        data.antagonist.units = ' (%)';
        data.antagonist.ylim = [-5 35];
        data.antagonist.labs = 'Antagonist act.';

        data.contralateral.value = mean(Data_active(:,:,4:6), 3, 'omitnan'); % antagonist
        data.contralateral.units = ' (%)';
        data.contralateral.ylim = [-5 35];
        data.contralateral.labs = 'Contralateral act.';
        
        % angle
        data.angle.value  = Data_active(:,:,12);
        data.angle.units = units{end-3};
        data.angle.ylim = [ymins(end-3) ymaxs(end-3)];
        data.angle.labs = labs{end-3};
        
        % angular velocity
        data.omega.value  = Data_active(:,:,13);
        data.omega.units = units{end-2};
        data.omega.ylim = [-250 250];
        data.omega.labs = 'Joint velocity';
        
        % torque
        data.torque.value = Data_active(:,:,14);
        data.torque.units = units{end-1};
        data.torque.ylim = [0 150];
        data.torque.labs = labs{end-1};
        
        % fascicle length
        data.length.value = Data_active(:,:,15);
        data.length.units = units{end-0};
        data.length.ylim = [50 170];
        data.length.labs = 'Fascicle length';
        
        %% calculate power
        data.power.value = data.torque.value .* data.omega.value * pi/180;
        data.power.labs = 'Power';
        data.power.units = ' (W)';
        data.power.ylim = [-400 200];
        
        %% calculate moment arm
        load('gravity.mat', 'Bs');
        Bs(Bs==0) = nan;
        
        data.momarm.value = nan(size(data.angle.value));
        
        if isfinite(Bs(P,1))
            data.momarm.value =  -polyval(Bs(P,:), data.angle.value * pi/180);
        else
            data.momarm.value = 5 * ones(size(data.power.value));
        end
        
        data.momarm.labs = 'Moment arm';
        data.momarm.units = ' (cm)';
        data.momarm.ylim = [0 5];
        
        %% calculate force and muscle power
        % r = (Data_active(:,:,:,rid)/100);
        for i = 1:size(data.length.value,2)
            %     for j = 1:size(data.length.value,3)
            vM(:,i) = grad5(data.length.value(:,i), mean(diff(tlins(i,:))));
            %     end
        end
        
        vM(vM==0) = nan;
        
        data.vel.value = vM;
        data.vel.labs = 'Velocity';
        data.vel.units = ' (mm/s)';
        data.vel.ylim = [-200 200];
        
        %% force
        data.force.value = data.torque.value ./  (data.momarm.value / 100) / 1000;
        data.force.labs = 'Force';
        data.force.units = ' (kN)';
        data.force.ylim = [0 5];
        
        %% power
        data.muscle_power.value = -data.vel.value .* data.force.value; % mm/s times kN
        data.muscle_power.labs = 'Power';
        data.muscle_power.units = ' (W)';
        data.muscle_power.ylim = [-400 200];
        
        flds = fields(data);
        
        %% resync 30 deg/s
        vels = [30 60 120 240 -30 -60 -120 -240 0 0 240];
        
        for k = [1 5]
            %     for P = Ps
            [~, ids] = min(movmean(sign(vels(k)) * data.omega.value(:,k),100));
            
            for i = 1:length(flds)
                data.(flds{i}).value(:,k) = [data.(flds{i}).value((ids):end,k); data.(flds{i}).value(1:(ids-1),k)];
            end
            %     end
        end
        
        %% compute the phases
        tcon = zeros(9,2);
        tecc = zeros(9,2);
        
        for k = 1:size(data.omega.value,2)
            
            % find the phases
            tcon(k,:) = [find(data.omega.value(10:end,k) > 20, 1, 'first')+10
                find(data.omega.value(:,k) > 20, 1, 'last')];
            
            tecc(k,:) = [find(data.omega.value(10:end,k) < -20, 1, 'first')+10
                find(data.omega.value(:,k) < -20, 1, 'last')];
            
        end
        
        %% saving
        cd(cybex_folder)
        save(['P', num2str(P), '_cycledata.mat'],  'data', 'tlins', 'Tcycle', 'tcon', 'tecc')
        
    end
end


