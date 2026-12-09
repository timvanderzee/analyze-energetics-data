function[Y, vels] = analyze_energetics(Ps, v, Pi, cor, i, type)

if nargin < 6
    type = 'joint-based';
end

if nargin < 5 || isempty(i)
    i = 1;
end

if nargin < 4 || isempty(cor)
    cor = 0;
end

cd('C:\Users\u0167448\Documents\GitHub\analyze-energetics-data\data')
load(['mechanics_v', num2str(v), '.mat'], 'W', 'conds', 'Ts', 'Tl', 'mTcycle', 'Iact', 'A', 'Wm', 'vm', 'X')
load('metabolics.mat', 'Pmet', 'Pmet_alt')

vels = vm(Ps,:)';

Pmet = Pmet(Ps,1:length(conds));
Pmet = Pmet_alt(Ps,1:length(conds));
% conds = {'c60','c120','c240', 'e60','e120','e240', 'ISOM_EXT', 'ISOM_FLEX', 'STR-SHOR'};

Act = A(1:length(conds),Ps,1);
Trq = X(1:length(conds),Ps,5);

Ant = X(1:length(conds),Ps,2);

%% compute efficiency
if strcmp(type, 'muscle-based')
    W = Wm;
end

Pav = W(1:length(conds),Ps,:) ./ mTcycle(1:length(conds));
eff         = Pav./Pmet' * 100;

% optionally, we can correct for isometric contraction time
if v == 1 && cor
    Tmax = 1/.374; % placeholder
    
    Tmax = 2;
    
    Piso = Pmet(:,7:8);
    N = size(Piso,1);
    
    % time the muscle was isometric
    % Tiso = Tmax/2 - [Ts(1:3) Tl(4:6) Tmax/2 Tmax/2 Ts(end)+Tl(end)];
    
    % fraction isometric compared to isometric condition
    % fiso = repmat(Tiso / (Tmax/2), N,1);
    fiso = [Iact(Ps,1:3)./Iact(Ps,8) Iact(Ps,4:7)./Iact(Ps,7) Iact(Ps,8)./Iact(Ps,8) Iact(Ps,9)./Iact(Ps,7)] * .5;
    
    % portion of metabolic rate due to contraction
    Pmet = Pmet - [Piso(:,2) .* fiso(:,1:3)  Piso(:,1) .* fiso(:,4:7) Piso(:,2) .* fiso(:,8) Piso(:,1) .* fiso(:,9)];
    
    Pmcor(:,:,1) = W(1:length(Tl),Ps,1) ./ (Tl+Ts)'; % net
    Pmcor(:,:,2) = W(1:length(Tl),Ps,2) ./ Ts'; % positive
    Pmcor(:,:,3) = W(1:length(Tl),Ps,3) ./ Tl'; % negative
    
    Pmet(Pmet<5) = nan;
    eff     = Pav./ Pmet' * 100;
end

%% assign to variable
if v == 1
    x = [1:3 -1:-1:-3 5:7];
else
    x = [1:4 -1:-1:-4];
end

% [~, id] = sort(x);

Y(:,:,1) = Act;
Y(:,:,2) = Trq;
% Y(:,:,3) = Pmet' ./ mean(Trq,1) * mean(Trq(:));
Y(:,:,3) = Pmet';
Y(:,:,4) = Trq./Pmet';
Y(:,:,5) = Pav(:,:,i);
Y(:,:,6) = eff(:,:,i);
Y(:,:,7) = Ant;

% legend('location', 'best')


end