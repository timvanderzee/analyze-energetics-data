function[M] = get_zero_angle(Ps, datafolder, githubfolder, visualize)

fs = 1000;
dt = 1/fs;

conds = {'_nulhoek'};

cd(fullfile(githubfolder, 'data'))
load('A0.mat','M')

for P = Ps
    disp(P)
    
    subject_folder = fullfile(datafolder, ['P', num2str(P)]);
    
    %% Cybex files
    cybex_folder = fullfile(subject_folder, 'cybex');
    
    if isfolder(cybex_folder)
        
        for j = 1:length(conds)
            
            cd(cybex_folder)
            filename = ['p', num2str(P), conds{j}, '.c3d'];
            
            if exist(filename, 'file')
                data = ezc3dRead(filename);
                
                % Read analog data
                analogData = data.data.analogs;  % [samples × channels]
                
                N = length(analogData);
                t = 0:dt:(N-1)*dt;
                
                %             Kangle = analogData(:,17) * 180/pi;
                
                [b,a] = butter(1, 0.2/(.5*fs), 'low');
                
                Kangle = analogData(:,17) * 180/pi;
                
                M(P) = mean(Kangle);
                
%                 nexttile

                if visualize
                    figure(P)
                    plot(t, Kangle)
                    yline(M(P), 'k--')
                end


            end
        end
    end
end

cd(fullfile(githubfolder, 'data'))
save('A0.mat','M')


