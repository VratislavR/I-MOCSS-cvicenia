% Návrh bandpass IIR filtra (Butterworth) a export koeficientov do C (CV3, CV6)
clear; clc;

order = 3;              % bandpass: počet koeficientov je 2*order + 1
Wn = [0.05 0.10];       % normované medzné frekvencie, 1 = fs/2

% Ak sú medzné frekvencie zadané v Hz, doplňte svoju nameranú fs:
% fs = ...;             % [Hz]
% Wn = [... ...] / (fs/2);

[b, a] = butter(order, Wn, 'bandpass');

export_c('a', 'float', a);
export_c('b', 'float', b);

freqz(b, a);
