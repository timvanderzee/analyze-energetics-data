function[] = analyze_cycle_data(Ps, type, Pi)

datafolder = 'C:\Users\u0167448\OneDrive - KU Leuven\10. Energetics\dataset'; 

Data = struct('agonist', [], 'antagonist', [], 'angle', [], 'omega',[], 'torque', [], 'length', [], ...
    'power', [], 'momarm', [], 'vel', [], 'force', [], 'muscle_power', [] );

%% lump participant data
Tcycles = nan(8, 32);
teccs = nan(9,2,32);
tcons = nan(9,2,32);

conds = {'c30', 'c60','c120','c240', 'e30', 'e60','e120','e240'};

for P = Ps

    cd(fullfile(datafolder, ['p', num2str(P)], 'cybex'))
    load(['P', num2str(P), '_cycledata.mat'], 'data', 'tlins', 'Tcycle', 'tcon')

    flds = fields(data);
    
    for j = 1:length(flds)
        Data.(flds{j})(:,:,P) = data.(flds{j}).value;
    end

    % for fascicle length, compute the delta
    Data.length(:,:,P) = Data.length(:,:,P) - mean(Data.length(:,:,P), 'all');
    
    Tcycles(:,P) = Tcycle(:,P);
    tcons(:,:,P) = tcon;
    
end

tcon = round(mean(tcons(1:4,:,:),3, 'omitnan'));
mTcycle = mean(Tcycles(1:length(conds),Ps),2, 'omitnan');
       
%% calculate activation and torque
A = nan(length(conds),11,5);
flds = fields(Data);
X = nan(length(conds),11,length(flds));


for P = Ps
    for k = 1:length(conds)
     
        % entire cycle
        A(k,P,1) = mean(Data.agonist(:,k,P), 'all');
        
        for i = 1:size(X,3)
            X(k,P,i) = mean(Data.(flds{i})(:,k,P), 'all', 'omitnan');
        end

    end
end


%% calculate work
W = nan(9,max(Ps),3);
Wm = nan(9, max(Ps), 3);


for P = Ps
    for k = 1:length(conds)
        
        Pnet = Data.power(:,k,P);
        
        isf = isfinite(Pnet);
        
        Ppos = Pnet;
        Pneg = Pnet;
        
        Ppos(Ppos<0) = 0;
        Pneg(Pneg>0) = 0;
        
        Pmus = Data.muscle_power(:,k,P);
        isfm = isfinite(Pmus);
        
        Pmpos = Pmus;
        Pmneg = Pmus;
        
        Pmpos(Pmpos<0) = 0;
        Pmneg(Pmneg>0) = 0;
        
        W(k,P,1) = trapz(tlins(k,isf), Pnet(isf));
        W(k,P,2) = trapz(tlins(k,isf), Ppos(isf));
        W(k,P,3) = trapz(tlins(k,isf), Pneg(isf));
        
        Wm(k,P,1) = trapz(tlins(k,isfm), Pmus(isfm));
        Wm(k,P,2) = trapz(tlins(k,isfm), Pmpos(isfm));
        Wm(k,P,3) = trapz(tlins(k,isfm), Pmneg(isfm));
        
    end
end

Wm(Wm==0) = nan;


%% calculate effective velocity
vm = nan(max(Ps),length(conds));
Ts = nan(1, length(conds));

tstart = [tcon(:,1); tcon(:,1)];
tstop = [tcon(:,2); tcon(:,2)];

for k = 1:length(conds)
     Ts(k) = tlins(k,tstop(k)) - tlins(k,tstart(k));
     
    for P = Ps
        vm(P,k) = mean(Data.vel(tstart(k):tstop(k),k,P));
    end
end

%% save
cd('C:\Users\u0167448\Documents\GitHub\analyze-energetics-data\data')
save(['mechanics_v', num2str(type), '.mat'], 'W', 'conds', 'Ts','mTcycle', 'A', 'vm', 'Wm', 'X')

end