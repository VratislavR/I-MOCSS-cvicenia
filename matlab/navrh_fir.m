% Návrh lowpass FIR filtra a export koeficientov do C (CV1, CV2, CV6)
clear; clc;

order = 50;             % rád filtra, počet koeficientov je order + 1
Wn = 0.05;              % normovaná medzná frekvencia, 1 = fs/2

% Ak je medzná frekvencia zadaná v Hz, doplňte svoju nameranú fs:
% fs = ...;             % [Hz]
% fc = ...;             % [Hz]
% Wn = fc / (fs/2);

b = fir1(order, Wn);    % predvolené okno funkcie fir1 je Hammingovo

export_c('b', 'float',   b);                    % CV2, variant 1
export_c('b', 'int64_t', round(b * 1000000));   % CV2, variant 2
export_c('b', 'int64_t', round(b * 1048576));   % CV2, variant 3

freqz(b, 1);
