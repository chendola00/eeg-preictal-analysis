function [z,valid] = wavelet_transform(x,fs,freq,cycles)
% Rows are frequencies; columns are time samples.
x = double(x(:).');
z = complex(nan(numel(freq),numel(x)));
valid = false(size(z));
for k = 1:numel(freq)
    s = cycles/(2*pi*freq(k));
    h = ceil(3*s*fs);
    t = (-h:h)/fs;
    w = exp(2i*pi*freq(k)*t).*exp(-t.^2/(2*s^2));
    w = w-mean(w);
    w = 2*w/sum(abs(w));
    n = numel(x)+numel(w)-1;
    y = ifft(fft(x,n).*fft(w,n));
    z(k,:) = y(h+1:h+numel(x));
    if 2*h < numel(x)
        valid(k,h+1:end-h) = true;
    end
end
z(~valid) = NaN;
end
