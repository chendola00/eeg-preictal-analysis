function x = load_eeg(c)
assert(isfile(c.edf),'EDF missing: %s',c.edf);
info = edfinfo(c.edf);
labels = strtrim(string(info.SignalLabels));
assert(all(labels(c.channels(:)) == string(c.labels(:))), ...
    'Unexpected EDF channel labels. Check channel mapping.');
fs = double(info.NumSamples(c.channels))/seconds(info.DataRecordDuration);
assert(all(fs == c.fs),'Unexpected sampling rate.');
t = edfread(c.edf);
x = zeros(sum(cellfun(@numel,t{:,c.channels(1)})),2);
for k = 1:2
    v = t{:,c.channels(k)};
    x(:,k) = double(vertcat(v{:}));
end
assert(all(isfinite(x(:))),'Nonfinite EEG samples.');
end
