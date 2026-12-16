function run_tests()
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'src')); c=config(); rng(42);
t=(0:4*c.fs-1)/c.fs;
a=sin(2*pi*20*t); b=sin(2*pi*20*t+pi/2);
z=wavelet_transform(a,c.fs,c.freq,c.cycles);
w=wavelet_transform(b,c.fs,c.freq,c.cycles);
[~,i]=max(mean(abs(z).^2,2,'omitnan'));
assert(c.freq(i)==20,'Wavelet peak test failed.');
v=compute_ispc(z,w); assert(v(i)>0.99,'Fixed phase test failed.');
assert(all(v(isfinite(v))<=1+1e-12),'ISPC range test failed.');
q=compute_ispc(ones(1,4),exp(1i*(0:3)*pi/2));
assert(q<1e-12,'Uniform phase test failed.');
f=figure('Color','w'); imagesc(t,c.freq,abs(z).^2,'AlphaData',isfinite(z)); axis xy; xlabel('Seconds'); ylabel('Hz'); title('Synthetic 20 Hz validation'); colorbar;
if ~isfolder(c.out), mkdir(c.out); end
exportgraphics(f,fullfile(c.out,'00_wavelet_validation.png'),'Resolution',300);
fprintf('All synthetic tests passed. Peak: %g Hz; ISPC: %.4f\n',c.freq(i),v(i));
end
