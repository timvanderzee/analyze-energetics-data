function[] = extract_faslen_and_phi(Ps, datafolder)

for P = Ps
    disp(P)

    subject_folder = fullfile(datafolder, ['P', num2str(P)]);
    ultrasound_folder = fullfile(subject_folder, 'ultrasound');
    
    
    if isfolder(ultrasound_folder)
        cd(ultrasound_folder)
        
        files = dir('*tracked.mat');
        
        for i = 1:length(files)
            
            disp(files(i).name);
            load(files(i).name, 'Fdat');
            
            if P == 24 && strcmp(files(i).name, 'p24_e30_tracked.mat') % sync issue
                delay = .6; % bit of a guess
            else
                delay = 2;
            end
            
            FL = Fdat.Region.FL;
            PEN = Fdat.Region.PEN;
            Time = Fdat.Region.Time + delay; % convert to nexus time
            
            newname = erase(files(i).name, '_tracked');
            
            save(newname, 'FL', 'PEN', 'Time')
        end
    end
end

end