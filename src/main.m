function main()
c = config(); rng(42);
if ~isfolder(c.out), mkdir(c.out); end
x = load_eeg(c);
N = c.duration*c.fs;
bi = c.baseline*c.fs+(1:N);
pi = (c.onset-c.duration)*c.fs+(1:N);
assert(max([bi pi])<=size(x,1),'Window exceeds recording.');
b = x(bi,:); p = x(pi,:);
[b1,~] = wavelet_transform(b(:,1),c.fs,c.freq,c.cycles);
b2 = wavelet_transform(b(:,2),c.fs,c.freq,c.cycles);
p1 = wavelet_transform(p(:,1),c.fs,c.freq,c.cycles);
p2 = wavelet_transform(p(:,2),c.fs,c.freq,c.cycles);
r.fullB = compute_ispc(b1,b2); r.fullP = compute_ispc(p1,p2);
r.bPower = abs(b1).^2; r.pPower = abs(p1).^2;
L = c.epoch*c.fs; E = N/L; F = numel(c.freq);
assert(mod(N,L)==0,'Epochs must divide window.');
B = nan(E,F); P = B; BP = B; PP = B;
for e = 1:E
    idx = (e-1)*L+(1:L);
    B(e,:) = compute_ispc(b1(:,idx),b2(:,idx)).';
    P(e,:) = compute_ispc(p1(:,idx),p2(:,idx)).';
    BP(e,:) = mean(r.bPower(:,idx),2,'omitnan').';
    PP(e,:) = mean(r.pPower(:,idx),2,'omitnan').';
end
r.ispc = statistical_analysis(B,P,c.freq,c.alpha);
r.power = statistical_analysis(BP,PP,c.freq,c.alpha);
writetable(r.ispc,fullfile(c.out,'ispc_statistics.csv'));
writetable(r.power,fullfile(c.out,'power_statistics.csv'));
plot_results(c,b,p,r);
fprintf('Analysis complete: %s\n',c.out);
disp(r.ispc); disp(r.power);
end
