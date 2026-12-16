
function plot_results(c,b,p,r)
% Generate publication-ready EEG analysis figures.

t = (0:size(b,1)-1)/c.fs;

baseColor = [0.20 0.35 0.60];
preColor = [0.85 0.25 0.15];

%% 01. Raw EEG windows

f = figure('Color','w','Position',[100 100 1100 700]);

amp = max(abs([b(:); p(:)]));
amp = max(50,ceil(amp/50)*50);

for k = 1:2
    subplot(2,2,k);
    plot(t,b(:,k),'Color',baseColor);
    title(['Baseline: ' c.labels{k}]);
    xlabel('Time within window (s)');
    ylabel('Amplitude (\muV)');
    ylim([-amp amp]);
    xlim([0 c.duration]);
    grid on;

    subplot(2,2,k+2);
    plot(t,p(:,k),'Color',preColor);
    title(['Pre-ictal: ' c.labels{k}]);
    xlabel('Time within window (s)');
    ylabel('Amplitude (\muV)');
    ylim([-amp amp]);
    xlim([0 c.duration]);
    grid on;
end

sgtitle('Baseline and Pre-ictal EEG Signals');
savefigpng(f,c,'01_eeg_windows');

%% 02. Power spectral density

f = figure('Color','w','Position',[100 100 1000 600]);
hold on;

[vb,hz] = pwelch(b(:,1),hann(2*c.fs), ...
    c.fs,2*c.fs,c.fs);

[vp,~] = pwelch(p(:,1),hann(2*c.fs), ...
    c.fs,2*c.fs,c.fs);

h1 = plot(hz,10*log10(max(vb,realmin)), ...
    'Color',baseColor,'LineWidth',1.5);

h2 = plot(hz,10*log10(max(vp,realmin)), ...
    'Color',preColor,'LineWidth',1.5);

xline(60,':','60 Hz','HandleVisibility','off');

xlim([0 62]);
xlabel('Frequency (Hz)');
ylabel('PSD (dB re 1 \muV^2/Hz)');
title(['Power Spectral Density: ' c.labels{1}]);
legend([h1 h2],{'Baseline','Pre-ictal'});
grid on;

savefigpng(f,c,'02_psd');

%% 03. Time-frequency wavelet power

f = figure('Color','w','Position',[100 100 1200 550]);

A = 10*log10(max(r.bPower,realmin));
A(isnan(r.bPower)) = NaN;

D = 10*log10(max(r.pPower,realmin));
D(isnan(r.pPower)) = NaN;

v = [A(isfinite(A)); D(isfinite(D))];

% Shared display limits using pooled percentiles.
lim = prctile(v,[2 98]);

for k = 1:2
    subplot(1,2,k);

    if k == 1
        y = A;
        ttl = 'Baseline';
    else
        y = D;
        ttl = 'Pre-ictal';
    end

    imagesc(t,c.freq,y,'AlphaData',isfinite(y));
    axis xy;
    caxis(lim);
    colormap(parula);

    cb = colorbar;
    cb.Label.String = 'Power (dB re 1 \muV^2)';

    title(ttl);
    xlabel('Time within window (s)');
    ylabel('Frequency (Hz)');
end

sgtitle(['Morlet Wavelet Power: ' c.labels{1}]);

savefigpng(f,c,'03_wavelet_power');

%% 04. Full-window ISPC

f = figure('Color','w','Position',[100 100 1000 600]);

plot(c.freq,r.fullB,'--', ...
    'Color',baseColor,'LineWidth',1.6);

hold on;

plot(c.freq,r.fullP,'-', ...
    'Color',preColor,'LineWidth',1.6);

ylim([0 1]);
xlim([0 60]);

xlabel('Frequency (Hz)');
ylabel('ISPC');
title('Full-window Phase Synchronization');

legend('Baseline','Pre-ictal','Location','best');
grid on;

savefigpng(f,c,'04_full_window_ispc');

%% 05. Epoch-based ISPC

plotstats(r.ispc,'ISPC', ...
    'Epoch-based Phase Synchronization', ...
    c,'05_epoch_ispc',baseColor,preColor);

%% 06. Epoch-based wavelet power

plotstats(r.power,'Wavelet power (\muV^2)', ...
    ['Epoch-based Wavelet Power: ' c.labels{1}], ...
    c,'06_epoch_power',baseColor,preColor);

%% 07. High-beta power comparison

f = figure('Color','w','Position',[100 100 950 600]);

T = r.power;
idx = T.Hz >= 20 & T.Hz <= 30;

h = bar(T.Hz(idx), ...
    [T.Baseline(idx),T.Preictal(idx)],'grouped');

h(1).FaceColor = baseColor;
h(2).FaceColor = preColor;

xlabel('Frequency (Hz)');
ylabel('Mean wavelet power (\muV^2)');

title('High-beta Wavelet Power (20-30 Hz)');
subtitle('Descriptive comparison; no FDR-significant differences');

legend('Baseline','Pre-ictal','Location','best');
grid on;

savefigpng(f,c,'07_high_beta_power');

end

%% Helper function: epoch statistics

function plotstats(T,label,ttl,c,name,baseColor,preColor)

f = figure('Color','w','Position',[100 100 1000 600]);

hold on;

h1 = errorbar(T.Hz,T.Baseline,T.BaselineSEM, ...
    '--','Color',baseColor,'LineWidth',1.3);

h2 = errorbar(T.Hz,T.Preictal,T.PreictalSEM, ...
    '-','Color',preColor,'LineWidth',1.3);

ix = T.FDRFlag;

if any(ix)
    h3 = plot(T.Hz(ix),T.Preictal(ix),'k*');

    legend([h1 h2 h3], ...
        {'Baseline','Pre-ictal','FDR flag'}, ...
        'Location','best');
else
    legend([h1 h2], ...
        {'Baseline','Pre-ictal'}, ...
        'Location','best');
end

xlabel('Frequency (Hz)');
ylabel(label);

title(ttl);
subtitle('Exploratory comparison (mean +/- SEM)');

xlim([0 60]);

if strcmp(label,'ISPC')
    ylim([0 1]);
end

grid on;

savefigpng(f,c,name);

end

%% Helper function: export figures

function savefigpng(f,c,name)

exportgraphics(f, ...
    fullfile(c.out,[name '.png']), ...
    'Resolution',300);

end
