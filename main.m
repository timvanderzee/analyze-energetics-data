clear all; close all; clc
datafolder = 'C:\Users\u0167448\OneDrive - KU Leuven\10. Energetics\dataset';
githubfolder = 'C:\Users\u0167448\Documents\GitHub\analyze-energetics-data';
addpath(genpath(githubfolder))

Ps = 29;

%% extract fascicle length from ultrasound file
% - correcting for sync offset
% - reducing the file size

tic
extract_faslen_and_phi(Ps, datafolder);
toc

%% analyze passive trial
% - extract gravitational torque
% - computed moment arm from change in fascicle length

tic
get_gravity(17:30, datafolder, githubfolder, 1);
toc

%% zero angle
tic
get_zero_angle(Ps, datafolder, githubfolder, 0);
toc

%% mvc
% - computes the MVC for each muscle

tic
get_MVC(Ps, datafolder, githubfolder, 0)
toc

%% convert
% C3D to MAT
% - downsampling with a factor 4
% - filtering EMG
% - correcting gravitational torque
% - combining cybex data with ultrasound data

convert_c3d_to_mat(Ps, datafolder, githubfolder)

%% cycle data
% - convert to data as function of cycle time
tic
get_cycle_data(16:30, datafolder, 0, 1:8)
toc

%% process data
% - convert to data as function of cycle time
tic
process_cycle_data(16:29, datafolder)
toc

%% figure 2
Ps = [16, 18:25, 27];
figure2(Ps)

%% get energetics
% - xlsx to .mat

get_energetics(Ps,  datafolder, githubfolder, 0)

%% analyze - dataset 2
close all
clc
Ps = 16:29;
analyze_cycle_data(Ps, 2, [])
 
 %% plot
close all
figure(1)
% Ps = [7:8, 10:15];
% Ps = [1:8, 10:15];
Ps = 1:15;
[eff1, vm1] = analyze_energetics(Ps, 1, 15, 0, 1);

%% plot - dataset 2
if ishandle(1), close(1); end
figure(1)
Ps = 16:29;
[Y, vm2] = analyze_energetics(Ps, 2, [], [], [], 'joint-based');

%% quick stats
Pmet = Y(:,:,2);

dPmet = Pmet(1:4,:) - Pmet(5:8,:);

if ishandle(2), close(2); end; figure(2)
bar(1:4, mean(dPmet,2, 'omitnan')); hold on
errorbar(1:4, mean(dPmet,2, 'omitnan'), std(dPmet,1,2, 'omitnan'), '.')


%%
figure(1)
set(gcf, 'units', 'normalized', 'position', [.1 .1 .31 .25])

%% metabolic cost figures
clc
% if ishandle(2), close(2); end; figure(2)
close all
[~, h, p] = make_metabolic_figures(vm2, Y, 2, Ps, []);

%%
figure(1)
set(gcf, 'units', 'normalized', 'position', [.1 .1 .31 .25])


%% efficiency figures
% i = 2;

eff = Y(:,:,4);

close all
figure(3)
% rat = make_efficiency_figures(vm1(1:6,:), eff1(1:6,:,:), 1, 1);
make_efficiency_figures(vm2, repmat(eff,1,1,3), 2, 1, Ps, 23)

%% analyze gender and sport effects
make_masterthesis_figures(eff1, eff2)








