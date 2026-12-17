function[] = get_gravity(Ps, datafolder, githubfolder, visualize)

% start with existing values
cd(fullfile(githubfolder, 'data'))
load('gravity.mat', 'As', 'Bs')

fs = 1000;
dt = 1/fs;

% fitting functions
func = @(a,x) a(1) * cosd(x-a(2)) + a(3);
cfunc = @(a,x,y) sum(abs(y - func(a,x)));

as = linspace(-90, 180, 100);

colors = lines(40);

for P = Ps
    disp(['Getting gravity torque from participant: ', num2str(P)])

    subject_folder = fullfile(datafolder, ['P', num2str(P)]);
    
    %% Cybex files
    cybex_folder = fullfile(subject_folder, 'cybex');
    
    if isfolder(cybex_folder)
        cd(fullfile(cybex_folder, 'MAT'))
        filename = ['p', num2str(P), '_ROM.mat'];
        
        if exist(filename, 'file')
            
            % load file
            load(filename, 't', 'Aknee', 'Vknee', 'Tknee');
          
            % determine static intervals
            [b,a] = butter(1, 0.2/(.5*fs), 'low');
            Vknee_filt = filtfilt(b,a,abs(Vknee));
            id = Vknee_filt(:) < (.01*180/pi); % & t(:) < 130;

            %% fit a cosine            
            A = fminsearch(@(a) cfunc(a,Aknee(id), Tknee(id)), [1 1 1]);
            
            % Save
            As(P,:) = A;
            
            %% optionally show
            if visualize
%                 figure(P)
                subplot(321)
                plot(t, Aknee, '-', t(id), Aknee(id), '.', 'color', colors(P,:));

                subplot(322)
                plot(t, Vknee, t, Vknee_filt, 'color', colors(P,:))

                subplot(323)
                plot(t, Tknee, t(id), Tknee(id), 'color', colors(P,:))

                subplot(324)
                plot(Aknee(id), Tknee(id),'.', 'color', colors(P,:))
              
                hold on
                plot(as, A(1)*cosd(as-A(2)) + A(3), 'color', colors(P,:));
            end
            

            
        else
            if P == 7 % take it from MVC and nulhoek

                
                filenames = {'p7_MVC_QUAD_L.c3d', 'p7_MVC_HAMS.c3d', 'p7_nulhoek.c3d'};
                
                for j = 1:length(filenames)
                    data = ezc3dRead(filenames{j});
                    
                    % Check available analog channels
                    analogLabels = data.parameters.ANALOG.LABELS.DATA;
                    
                    % Read analog data
                    analogData = data.data.analogs;  % [samples × channels]
                    
                    
                    N = length(analogData);
                    t = 0:dt:(N-1)*dt;
                    
                    [b,a] = butter(1, 0.5/(.5*fs), 'low');
                    
                    Aknee = analogData(:,17) * 180/pi;
                    Tknee = analogData(:,20) * 1000;
                    Vknee = analogData(:,18);
                    Vknee_filt = filtfilt(b,a,abs(Vknee));
                    
                    id = t < 5;
                    
%                     figure(P)
                    subplot(311)
                    plot(t(id), Aknee(id)); hold on
                    
                    subplot(312)
                    plot(t(id), Tknee(id)); hold on
                    
                    subplot(313)
                    plot(Aknee(id), Tknee(id),'.'); hold on
                    
                    mKangle(j) = mean(Aknee(id));
                    mKtorq(j) = mean(Tknee(id));
                end
                
                A = fminsearch(@(a) cfunc(a,mKangle, mKtorq), [1 1 1]);
                hold on
                plot(as, A(1)*cosd(as-A(2)) + A(3));
                
                % Save
                As(P,:) = A;
                
            
            else
                
                disp('Could not find file')
            end
        end
            
        
        %% extract moment arm
        ultrasound_folder = fullfile(subject_folder, 'ultrasound');
        
        if isfolder(ultrasound_folder)
            cd(ultrasound_folder)
            filename = ['p', num2str(P), '_ROM.mat'];
            
            load(filename, 'Time', 'FL');

            Faslen = interp1(Time, FL, t) / 10; % mm -> cm
            
            Faslen(t > 100) = nan;
            
            if P == 10
                Faslen(t > 50 & t < 70) = nan;
            elseif P == 11
                Faslen(t > 120) = nan;
            elseif P == 15
                Faslen(t > 90) = nan;
            end
            
            isf = isfinite(Faslen);
            p0 = polyfit(Aknee(id(:)&isf(:)) * pi/180, Faslen(id(:)&isf(:)), 2);
            options = optimoptions('fmincon','display','none');
            
            p = fmincon(@(p) fitp(p, Aknee(id(:)&isf(:)) * pi/180,  Faslen(id(:)&isf(:))), p0, [1 0 0; 0 1 0], [0 -2], ...
                [], [], [], [], [], options);
            
            pd = polyder(p);
            
            if visualize
%                 figure(P)

                subplot(325)
                plot(t, Faslen, 'color', colors(P,:)); hold on
                plot(t(id), Faslen(id),'.', 'color', colors(P,:)); hold on

                subplot(326)
                plot(Aknee(id), Faslen(id), '.', 'color', colors(P,:)); hold on
                plot((0:80), polyval(p, (0:80)* pi/180), 'color', colors(P,:));
            end
            
%             nexttile
            plot((0:80), -polyval(pd, (0:80)* pi/180), '--', 'color', colors(P,:));

            % save
            Bs(P,:) = pd;
            
        else
            Bs(P,:) = nan(1,2);
        end
                
    end
end


if visualize
    titles = {'Angle', 'Velocity', 'Torque', 'Torque-angle', 'Fascicle length', 'Length-angle'};

    for i = 1:6
        subplot(3,2,i)
        box off
        title(titles{i})

        if i < 5
            xlim([0 max(t)])
        end

    end
end

%% save
cd(fullfile(githubfolder, 'data'))
save('gravity.mat', 'As', 'Bs')

end


%%
function[cost] = fitp(p, x, y)

yf = polyval(p, x);
cost = sum((y(:)-yf(:)).^2);

end



