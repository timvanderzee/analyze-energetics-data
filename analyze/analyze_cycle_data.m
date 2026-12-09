function[hh] = analyze_cycle_data(Ps, type, Pi)
% type = 2;

% profile on
if type == 1
    conds = {'c60','c120','c240', 'e60','e120','e240', 'ISOM_EXT', 'ISOM_FLEX', 'STR-SHOR'};
    vels = [60 120 240 -60 -120 -240 0 0 240];
    
elseif type == 2
    conds = {'c30', 'c60','c120','c240', 'e30', 'e60','e120','e240'};
    vels = [30 60 120 240 -30 -60 -120 -240 0 0 240];
    
end

cd('C:\Users\u0167448\OneDrive - KU Leuven\10. Energetics\dataset')
load('Processed_data.mat', 'data', 'tlins', 'mTcycle', 'tcon', 'tecc')

%% resync the isometric and 30 deg/s
% if type == 1
%     for k = 7:8
%         for P = Ps
% 
%             [~, ids] = max(diff(movmean(Data_active(:,k,P,Tid),100)));
% 
%             for i = 1:size(Data_active,4) % variables
% 
%     %             Data_passive(:,k,P,i) = [Data_passive((ids):end,k,P,i); Data_passive(1:(ids-1),k,P,i)];
%                 Data_active(:,k,P,i) = [Data_active((ids):end,k,P,i); Data_active(1:(ids-1),k,P,i)];
%             end
%         end
%     end
% else

% 


%% activation time integral
act = data.agonist.value;

tstart =  min([tcon(:,1) tecc(:,1)],[],2);
tstop =  1000 * ones(size(tstart));
tstart(7:8) = 1;
tstop(7:8) = 1;

tstart = [tcon(1:3,1); tecc(4:6,1); 1; 1; tecc(9,1)];
tstop = [tecc(1:3,2); tcon(4:6,2); 1000; 1000; tcon(9,end)];

% if ishandle(100), close(100); end
% close all

Iact = nan(max(Ps),9);
for k = 1:length(conds)

    if ~strcmp(conds{k}(1), 'I')

        % remove contraction part
        act(tstart(k):tstop(k),k,:) = 0;
    end
    
    for P = Ps
        isf = isfinite(act(:,k,P));
        Iact(P,k) = trapz(tlins(k,isf), act(isf,k,P));
        
    end
  
end
        

        
%% calculate activation and torque
A = nan(length(conds),11,5);

flds = fields(data);
X = nan(length(conds),11,length(flds));


for P = Ps
    for k = 1:length(conds)
     
        % entire cycle
        A(k,P,1) = mean(data.agonist.value(:,k,P), 'all');
        
        for i = 1:size(X,3)
            X(k,P,i) = mean(data.(flds{i}).value(:,k,P), 'all', 'omitnan');
        end

    end
end


%% calculate work
W = nan(9,max(Ps),3);
Wm = nan(9, max(Ps), 3);

% Wpos = nan(9,11);
% Wneg = nan(9,11);

for P = Ps
    for k = 1:length(conds)
        
        Pnet = data.power.value(:,k,P);
        
        isf = isfinite(Pnet);
        
        Ppos = Pnet;
        Pneg = Pnet;
        
        Ppos(Ppos<0) = 0;
        Pneg(Pneg>0) = 0;
        
        Pmus = data.muscle_power.value(:,k,P);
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

if type == 1
    tstart = [tcon(1:3,1); tecc(4:6,1); 1; 1; tcon(9,1)];
    tstop = [tcon(1:3,2); tecc(4:6,2); 1000; 1000; tcon(9,end)];
else
    tstart = [tcon(1:4,1); tecc(5:8,1)];
    tstop = [tcon(1:4,2); tecc(5:8,2)];
end

for P = Ps
    for k = 1:length(conds)

        vm(P,k) = mean(data.vel.value(tstart(k):tstop(k),k,P));


    end
end
        
%% calculate time shortening and lengthening
for k = 1:length(conds)
    if tcon(k,2) > 0
        Ts(k) = tlins(k,tcon(k,2)) - tlins(k,tcon(k,1));
        Tl(k) = tlins(k,tecc(k,2)) - tlins(k,tecc(k,1));
    end
end


%% save
cd('C:\Users\u0167448\Documents\GitHub\analyze-energetics-data\data')
save(['mechanics_v', num2str(type), '.mat'], 'W', 'conds', 'Ts', 'Tl', 'mTcycle', 'Iact', 'A', 'vm', 'Wm', 'X')