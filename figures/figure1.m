function[] = figure1(Ps)

close all
cd('C:\Users\u0167448\OneDrive - KU Leuven\10. Energetics\dataset')
load('cycle_data.mat', 'tlin', 'Data_active', 'labs', 'units','ymins', 'Tcycle')

act = mean(Data_active(:,:, :, 1:3), 4, 'omitnan');



colors = lines(2);
ls = {'-', '-'};

ks = [1:4; 5:8];

bs = linspace(-.3, .7, 4);

[M] = get_zero_angle(Ps);

phi = M(Ps) - Data_active(:,:, :, 12);

titles = {'Concentric', 'Eccentric'};

N = 650;

for jj = 1:2
    subplot(1,2,jj)
     
    
    patch([20 100 100 20], [15 15 25 25], [.6 .6 .6], 'linestyle', 'none'); hold on
    plot([0 100], [0 0], 'k-')
        
    for k = 1:size(ks,2) 
        plot(phi(:,ks(jj,k), Ps), act(:,ks(jj,k), Ps), '-', 'linewidth', 2, 'color', [.8 .8 .8], 'linestyle', ls{jj}); hold on  
    end

    for k = 1:size(ks,2) 
        plot(phi(1:N,ks(jj,k), Ps), act(1:N,ks(jj,k), Ps), '-', 'linewidth', 2, 'color', brighten(colors(jj,:), bs(k)), 'linestyle', ls{jj}); hold on   
        plot(phi(N,ks(jj,k), Ps), act(N,ks(jj,k), Ps), 'ko', 'markerfacecolor', brighten(colors(jj,:), bs(k)))
    end
    
    plot([0 100], [20 20], 'w--', 'linewidth', 2)
    xlim([20 100])
    ylim([-2 40])
    box off
    xlabel('Knee angle (deg)')
    ylabel('Quadriceps activation (%MVC)')
    title(titles{jj})
%     yline(0, 'k-')

end

