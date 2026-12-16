function c = config()

c.root = fileparts(fileparts(mfilename('fullpath')));

c.edf = fullfile(c.root,'data','chb01_03.edf');
c.out = fullfile(c.root,'results','reanalysis');

c.fs = 256;

c.channels = [1 3];
c.labels = {'FP1-F7','T7-P7'};

c.baseline = 500;
c.onset = 2996;
c.duration = 10;
c.epoch = 2;

c.freq = 2:2:60;
c.cycles = 6;
c.alpha = 0.05;

end