function[] = get_energetics(Ps, datafolder, githubfolder, visualize)

colors = lines(8);

if Ps < 16
    conds = {'c60','c120','c240', 'e60','e120','e240', 'ISOM_EXT', 'ISOM_FLEX', 'STR-SHOR'};
else
    conds = {'c30', 'c60','c120','c240', 'e30', 'e60','e120','e240'};
end

for i = 1:30
    
%     Sdata(i).tstop = 10:10:90;

    if i < 16
        Sdata(i).tstop = 11:10:91; % new default?
    else
        Sdata(i).tstop = 11:10:81; % new default?
    end

end

% exceptions
Sdata(1).tstop = [10 21:10:91];
Sdata(2).tstop = [10 26:10:96];
Sdata(3).tstop = [11 25:10:95];
Sdata(4).tstop = (11:10:91);
Sdata(5).tstop = [(11:10:81), 92];
% 6 unclear to me
% 7 seems default
Sdata(8).tstop = [10, 30, 43:10:103]; % made up, need to verify
Sdata(8).tstop = [11, 31, 43:10:103]; % verified
% 10-16 seems default
% Sdata(16).tstop = 10:10:80; % wrong?
% 17-19 default
Sdata(20).tstop(end-1:end) = [69 79]; % from merging files
Sdata(21).tstop = 12:10:82; % based on excel
% 22 default
Sdata(23).tstop = [11:10:51 63:10:83]; % checked
Sdata(24).tstop = [13, 24:10:84]; % guess

% pause because of US issue
Sdata(26).tstop = [11, 31:10:91]; 

% last trial was not recorded initially
Sdata(27).tstop = [11:10:71, 90]; 

% cybex froze halfway
Sdata(28).tstop = [11:10:41, 62:10:92]; 

% regular
Sdata(29).tstop = [11:10:81]; 
Sdata(30).tstop = [11:10:81]; 
Sdata(31).tstop = [10, 20, 31:10:61, 72, 82]+6;
Sdata(32).tstop = [12:10:72, 84];

% order (relevant for energetics)
Sdata(1).order = [8 2 9 5 6 4 1 7 3];
Sdata(2).order = [9 8 2 4 6 3 7 1 5];
Sdata(3).order = [8 1 7 3 5 9 4 6 2];
Sdata(4).order = [1 4 5 2 8 7 9 3 6];
Sdata(5).order = [8 9 4 6 1 5 2 7 3];
Sdata(6).order = [8 9 2 4 7 5 1 6 3];
Sdata(7).order = [3 4 2 5 7 9 8 6 1];
Sdata(8).order = [6 3 7 8 5 1 2 4 9];
Sdata(9).order = [5 2 1 7 6 8 9 3 4];
Sdata(10).order = [7 2 8 5 6 9 4 1 3];
Sdata(11).order = [4 3 7 9 8 1 5 6 2];
Sdata(12).order = [5 7 8 3 6 1 2 4 9];
Sdata(13).order = [5 8 3 9 2 7 6 1 4];
Sdata(14).order = [9 2 1 6 8 3 7 4 5];
Sdata(15).order = [7 4 9 5 1 3 2 6 8];
Sdata(16).order = [8 3 6 7 5 1 2 4 9];
Sdata(17).order = [6     1     5     3     7     2     8     4];
Sdata(18).order = [8     6     4     5     1     7     3     2];
Sdata(19).order = [7     6     3     8     5     4     1     2];
Sdata(20).order = [4     6     2     7     3     8     5     1];
Sdata(21).order = [4     5     8     6     3     7     1     2];
Sdata(22).order = [3     7     1     4     2     8     6     5];
Sdata(23).order = [8     2     3     1     6     5     4     7];
Sdata(24).order = [5     2     1     7     6     8     3     4];
Sdata(25).order = [4     3     8     1     5     2     6     7];
Sdata(26).order = [6     3     7     8     5     1     2     4];
Sdata(27).order = [5     2     6     4     8     7     1     3];
Sdata(28).order = [6     1     4     3     8     7     2     5];
Sdata(29).order = [4     5     6     3     7     2     1     8];
Sdata(30).order = [3     2     5     4     7     6     1     8];
Sdata(31).order = [6     4     3     5     7     2     8     1];
Sdata(32).order = [5     3     7     4     1     6     2     8];

% pre-allocate
N = 9;
M = max(Ps);

Pmetn   = nan(M,N,2);
VO2_rest = nan(M,1);
RQ_rest = nan(M,1);

cd('C:\Users\u0167448\Documents\GitHub\analyze-energetics-data\data')
load('metabolics.mat', 'Pmet', 'Pmet_alt')

for P = Ps

    
    %% analyze energetics    
    foldername = [datafolder, '\P', num2str(P)];
    
    if isfolder(foldername)
    cd(foldername)
    
    if P ~= 20
        filename = ['P',num2str(P), '.xlsx'];

        time = readmatrix(filename,   "OutputType",  "datetime", "Range", 'J:J');
        VO2r = readmatrix(filename, "Range", 'O:O');
        RQr = readmatrix(filename, "Range", 'Q:Q');

        tr = hour(time)*60 + minute(time) + second(time)/60;
    
    else
        load(['P',num2str(P), '.mat'], 'tr', 'VO2r', 'RQr')
    end
    
    tint = 0:(1/60):max(tr);
    
    % get finite values
    isf = isfinite(tr);
    tf = tr(isf);
    VO2f = VO2r(isf);
    RQf = RQr(isf);
    
    % get unique values
    [~, isu] = unique(tf);
    tu = tf(isu);
    VO2 = VO2f(isu);
    RQ = RQf(isu);
    
    % interpolate
    VO2i = interp1(tu, VO2, tint);
    RQi = interp1(tu, RQ, tint);
    
    % moving average
    VO2a = movmean(VO2i, [2 0],'SamplePoints',tint);
    RQa = movmean(RQi, [2 0],'SamplePoints',tint);
    
    % net oxygen consumption
    VO2a3 = movmean(VO2i, [3 0],'SamplePoints',tint);
    RQa3 = movmean(RQi, [3 0],'SamplePoints',tint);
%     [VO2_rest(P), mid] = min(movmean(VO2i, 10, 'Endpoints', 'discard'));
    [VO2_rest(P)] = mean(VO2i(tint<5), 'omitnan');
    
    [RQ_rest(P)] = mean(RQi(tint<5), 'omitnan');
%     RQ_rest(P) = RQa3(mid);
    
    % baseline subtracted
    VO2n_raw = VO2i - VO2_rest(P); % raw
    VO2n_smooth = VO2a - VO2_rest(P); % smooth
    
    if visualize
        figure(P)
        nexttile
        plot(tr, VO2r - VO2_rest(P), 'color', [.8 .8 .8]); hold on
        plot(tint, VO2n_smooth,'-', 'color', colors(2,:), 'linewidth', 2)
        title('VO2')

        yline(0,'k--')
    end
    
    tstop = Sdata(P).tstop;
    VO2m = nan(2, length(tstop));
    for i = 1:length(tstop)
        
        VO2m(1,i) = interp1(tint, VO2n_smooth, tstop(i));

        if visualize
            xline(tstop(i), 'k--')
            xline(tstop(i)-5, 'r--')
            text(tstop(i), 1200, conds{Sdata(P).order(i)}, 'fontsize', 8, 'HorizontalAlignment', 'center')

            plot(tstop(i), VO2m(1,i), 'ko')
        end
        
        % integral method
        id = tint > (tstop(i)-5) & tint < (tstop(i) + 5);
        
        if P == 24 && i == 6 % mistake
            task_duration = 4;
        else
            task_duration = 5;
        end
        
        VO2m(2,i) = trapz(tint(id), VO2n_raw(id)) / task_duration;
        
    end
    
    if visualize
        nexttile
        plot(tr, RQr, 'color', [.8 .8 .8]); hold on
        plot(tint, RQa,'-', 'color', colors(2,:), 'linewidth', 2)
        title('RQ')

        yline(RQ_rest(P),'k--')
    end
    
    RQm = nan(1, length(tstop));
    for i = 1:length(tstop)
    if visualize
        xline(tstop(i), 'k--')

        plot(tstop(i), RQm(1,i), 'ko')
    end
            
        RQm(1,i) = interp1(tint, RQa, tstop(i));
        
        % integral method
        id = tint > (tstop(i)-5) & tint < (tstop(i) + 5);
        RQm(2,i) = trapz(tint(id), RQi(id)) / 10;
    end
    
    % calc metabolic energy expenditure according to Brockway
    RQdata = [0.7145; 1];
    joule_per_o2_data = [19.8071 21.0956] * 1e3;
    joule_per_o2 = polyval(polyfit(RQdata, joule_per_o2_data, 1), RQm); % Joule per L
    
        % calculate net metabolic rate
        for i = 1:2 
            Pmetn(P,1:length(VO2m),i) = (VO2m(i,:) /1000 / 60) .* joule_per_o2(i,:); % W
        end
        
        joule_per_o2r = polyval(polyfit(RQdata, joule_per_o2_data, 1), RQ_rest(P)); % Joule per L
        Pmetr(P) = (VO2_rest(P) /1000 / 60) .* joule_per_o2r; % W
    end 
end

%% summary graphs
% vels = [60 120 240 -60 -120 -240 -5 5 0];
% Pmet = nan(max(Ps), 9);

% Pmet_alt = Pmet;

for P = Ps
    order = Sdata(P).order;

    for i = 1:length(order)
        id = find(order == i);
    
        Pmet(P,i) = Pmetn(P, id,1);
        Pmet_alt(P,i) = Pmetn(P, id,2);
    end
end


% N = length(order);
% Sm = mean(Pmet,2);
% Pmetc = Pmet - Sm + mean(Sm, 'omitnan');

if visualize
    if ishandle(300), close(300); end
    figure(300)
    for P = Ps
        nexttile
        bar(1:9, Pmet(P,:)); hold on
        plot(1:9, Pmet_alt(P,:), 'linewidth', 2)
    end

    xticklabels(conds)

    % xticklabels(conds);
    ylabel('Metabolic rate (W)')
    box off
    xlabel('Angular velocity condition (deg/s)') 
end

%% save
cd(fullfile(githubfolder, '\data'))
save('metabolics.mat', 'Pmet', 'Sdata', 'Pmet_alt', 'Pmetr')