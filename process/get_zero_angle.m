function[M] = get_zero_angle(Ps, datafolder, githubfolder, visualize)

conds = {'_nulhoek'};

cd(fullfile(githubfolder, 'data'))
load('A0.mat','M')

for P = Ps
    disp(['Getting zero angle from participant: ', num2str(P)])
    
    subject_folder = fullfile(datafolder, ['P', num2str(P)]);
    cybex_folder = fullfile(subject_folder, 'cybex');
    
    if isfolder(cybex_folder)
        for j = 1:length(conds)
            
            cd(fullfile(cybex_folder, 'MAT'))
            filename = ['p', num2str(P), conds{j}, '.mat'];
            
            if exist(filename, 'file')
                
                % load file
                load(filename, 't', 'Aknee');
 
                % determine the mean
                M(P) = mean(Aknee);
                
                if visualize
                    nexttile
                    plot(t, Aknee)
                    yline(M(P), 'k--')
                end

            else
                disp('Could not find file')
            end
        end
    end
end

%% save
cd(fullfile(githubfolder, 'data'))
save('A0.mat','M')


