function[] = process_cycle_data(Ps, datafolder)

cd(datafolder)
load('cycle_data.mat', 'tlin', 'Data_active', 'Data_passive', 'Tcycle', 'labs', 'units', 'ymaxs', 'ymins')

%% exclude some data
Data_active(:,:,2:6,9) = nan;       % GL quality bad
Data_active(:,:,[7 10],11) = nan;   % TA quality bad
Data_active(:,:,11,8) = nan;        % SM quality bad
Data_active(:,:,31,7) = nan;        % BF cross-talk

%% replace zeros with NaNs for subjects missing ultrasound
Faslen = Data_active(:,:,:,15);
Faslen(Faslen == 0) = nan;

% remove individual offset
mFaslen = squeeze(mean(mean(Faslen,1, 'omitnan'),2, 'omitnan'));

for i = 1:size(Faslen,3)
    Faslen(:,:,i) = Faslen(:,:,i) - mFaslen(i) + mean(mFaslen, 'omitnan');
end

Data_active(:,:,:,15) = Faslen;

%% correct torque wrt max
% Data_active(:,:,:,end) = Data_active(:,:,:,end) ./ reshape(max(Tknee,[],2),1,1,15) * 100;
% units{14} = ' (%)';
ymins(14) = -5;

%% compute time vector
% compute mean tlin from mean Tcycle
Tcycle(Tcycle == 0) = nan;
mTcycle = mean(Tcycle(1:8,Ps),2, 'omitnan');

tlins = nan(9, size(Data_active,1));
for k = 1:8
    tlins(k,:) = linspace(0,mTcycle(k), size(Data_active,1));
end


%% create data struct
data.agonist.value = mean(Data_active(:,:,:,1:3), 4, 'omitnan'); % agonist
data.agonist.units = ' (%)';
data.agonist.ylim = [-5 35];
data.agonist.labs = 'Agonist act.';

data.antagonist.value = mean(Data_active(:,:,:,7:9), 4, 'omitnan'); % antagonist
data.antagonist.units = ' (%)';
data.antagonist.ylim = [-5 35];
data.antagonist.labs = 'Antagonist act.';

% angle
data.angle.value  = Data_active(:,:,:,12);
data.angle.units = units{end-3};
data.angle.ylim = [ymins(end-3) ymaxs(end-3)];
data.angle.labs = labs{end-3};

% angular velocity
data.omega.value  = Data_active(:,:,:,13);
data.omega.units = units{end-2};
data.omega.ylim = [-250 250];
data.omega.labs = 'Joint velocity';

% torque
data.torque.value = Data_active(:,:,:,14);
data.torque.units = units{end-1};
data.torque.ylim = [0 150];
data.torque.labs = labs{end-1};

% fascicle length
data.length.value = Data_active(:,:,:,15);
data.length.units = units{end-0};
data.length.ylim = [50 170];
data.length.labs = 'Fascicle length';

%% calculate power
data.power.value = data.torque.value .* data.omega.value * pi/180;
data.power.labs = 'Power';
data.power.units = ' (W)';
data.power.ylim = [-400 200];

%% calculate moment arm
load('momarm.mat', 'Bs');
Bs(Bs==0) = nan;

data.momarm.value = nan(size(data.angle.value));

for P = Ps
    
    if isfinite(Bs(P,1))    
        data.momarm.value(:,:,P) =  -polyval(Bs(P,:), data.angle.value(:,:,P) * pi/180);
    else
        data.momarm.value(:,:,P) = 5;
    end
    
end

data.momarm.labs = 'Moment arm';
data.momarm.units = ' (cm)';
data.momarm.ylim = [0 5];


%% calculate force and muscle power
% r = (Data_active(:,:,:,rid)/100);
for i = 1:size(data.length.value,2)
    for j = 1:size(data.length.value,3)
        vM(:,i,j) = grad5(data.length.value(:,i,j), mean(diff(tlins(i,:))));
    end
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
    for P = Ps
        [~, ids] = min(movmean(sign(vels(k)) * data.omega.value(:,k,P),100));

        for i = 1:length(flds)
            data.(flds{i}).value(:,k,P) = [data.(flds{i}).value((ids):end,k,P); data.(flds{i}).value(1:(ids-1),k,P)];
        end
    end
end


%% compute the phases

tcon = zeros(9,2);
tecc = zeros(9,2);

for k = 1:size(data.omega.value,2)
        
    % find the phases
    tcon(k,:) = [find(data.omega.value(10:end,k,Ps(1)) > 20, 1, 'first')+10 
                 find(data.omega.value(:,k,Ps(1)) > 20, 1, 'last')];

    tecc(k,:) = [find(data.omega.value(10:end,k,Ps(1)) < -20, 1, 'first')+10 
                 find(data.omega.value(:,k,Ps(1)) < -20, 1, 'last')];

end

%% save
cd(datafolder)
save('Processed_data.mat', 'data', 'tlins', 'mTcycle', 'tcon', 'tecc')
end

