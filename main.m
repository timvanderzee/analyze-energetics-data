clear all; close all; clc
datafolder = 'C:\Users\u0167448\OneDrive - KU Leuven\10. Energetics\dataset';
githubfolder = 'C:\Users\u0167448\Documents\GitHub\analyze-energetics-data';
addpath(genpath(githubfolder))

Ps = 28;
visualize = 1;

%% convert
% C3D to MAT
%
% input: pX_c60.c3d, pX_c120.c3d etc (OneDrive)
% output: pX_c60.mat, pX_c120.mat etc (OneDrive)
disp('convert')

tic
convert_c3d_to_mat(17:30, datafolder, githubfolder)
toc

%% extract fascicle length from ultrasound file
% - correcting for sync offset
% - reducing the file size
disp('extract fascicle length from ultrasound file')

tic
extract_faslen_and_phi(Ps, datafolder);
toc

%% analyze passive trial
% - extract gravitational torque
% - computed moment arm from change in fascicle length
disp('analyze passive trial')
close all

tic
get_gravity(32, datafolder, githubfolder, visualize);
toc

%% zero angle
disp('zero angle')

tic
get_zero_angle(16:32, datafolder, githubfolder, 1);
toc

%% mvc
% - computes the MVC for each muscle
disp('mvc')
close all
clc

visualize = 1;

tic
get_MVC(32, datafolder, githubfolder, visualize)
toc

%% filter
% - downsampling with a factor 4
% - filtering EMG
% - correcting gravitational torque
% - combining cybex data with ultrasound data
% - combines trials into single files
%
% input: pX_c60.mat, pX_c120.mat etc (OneDrive)
% output: pX_data.mat (OneDrive)
%
tic
filter_data(30, datafolder, githubfolder)
toc

%% analyze EMG
analyze_EMG(16:32, githubfolder, datafolder, visualize)

%% cycle data
% - convert to data as function of cycle time
% input: PX_data.mat (OneDrive)
% output: cycle_data.mat
visualize = 0;
trials = 1:8;
Ps = 32;

close all
tic
% profile on
get_cycle_data(Ps, datafolder, visualize, trials)
% profile viewer
toc

% %% process data
% % - convert to data as function of cycle time
% % input: cycle_data.mat
% % output: Processed_data.mat
% 
% tic
% process_cycle_data(Ps, datafolder)
% toc

%% get energetics
% input: raw xlsx files
% output: metabolics.mat

tic
get_energetics(Ps,  datafolder, githubfolder, visualize)
toc

return
%% figure 2
Ps = [16, 18:25, 27, 31];
figure2(Ps)

%% analyze - dataset 2
% input: Processed_data.mat
% output: mechanics.mat

close all
clc
Ps = 16:32;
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








