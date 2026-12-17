% Nakreslí obrázky k teórii (docs/obr) a vypíše čísla použité v príkladoch.
% Parametre môžete meniť a sledovať, čo sa stane.
clear; clc; close all;
vystup = fullfile(fileparts(mfilename('fullpath')), '..', 'docs', 'obr');
m = [37 125 224]/255;  o = [244 114 48]/255;  s = [0.4 0.4 0.4];    % modrá, oranžová, sivá

%% CV1: vzorkovanie a schody na výstupe DAC
fs = 10000; f = 500; Ts = 1/fs;
t = linspace(0, 2e-3, 2000); n = 0:20;
x = @(t) 1.65 + 0.5*sin(2*pi*f*t);
figure('Color','w','Position',[50 50 900 380]); hold on;
plot(t*1e3, x(t), 'Color', m, 'LineWidth', 2);
stairs(n*Ts*1e3, round(x(n*Ts)/3.3*255)/255*3.3, 'Color', o, 'LineWidth', 2);
plot(n*Ts*1e3, x(n*Ts), 'o', 'MarkerSize', 8, 'MarkerFaceColor', m, 'MarkerEdgeColor', 'w');
uprav('čas [ms]', 'napätie [V]'); xlim([0 2]); ylim([1 2.4]);
legend({'spojitý vstup','výstup DAC (schody)','vzorky'}, 'Location','northeast', 'Box','off');
uloz(vystup, 'cv1-vzorkovanie');

%% CV1: aliasing
fs = 10000; n = 0:10;
figure('Color','w','Position',[50 50 900 340]); hold on; t = linspace(0, 1e-3, 4000);
plot(t*1e3, -sin(2*pi*9000*t), 'Color', m, 'LineWidth', 2);
plot(t*1e3, sin(2*pi*1000*t), '--', 'Color', o, 'LineWidth', 2);
plot(n/fs*1e3, sin(2*pi*1000*n/fs), 'o', 'MarkerSize', 9, 'MarkerFaceColor', [.1 .1 .1], 'MarkerEdgeColor', 'w');
uprav('čas [ms]', 'signál'); ylim([-1.2 1.75]);
legend({'skutočný vstup 9 kHz','zdanlivý signál 1 kHz','vzorky pri f_s = 10 kHz'}, 'Location','north', 'Orientation','horizontal', 'Box','off');
uloz(vystup, 'cv1-aliasing');

%% CV1: priemer potláča šum, ale rozmazáva hrany
rng(1); n = 0:299; cisty = double(n >= 100 & n < 200); zasum = cisty + 0.25*randn(size(n));
figure('Color','w','Position',[50 50 900 320]); tiledlayout(1,3,'TileSpacing','compact');
for M = [1 4 25]
    nexttile; hold on; plot(n, filter(ones(1,M)/M, 1, zasum), 'Color', m, 'LineWidth', 1.3);
    plot(n, cisty, 'Color', o, 'LineWidth', 1.5);
    if M == 1, t = 'bez filtra'; else, t = sprintf('priemer, počet vzoriek %d', M); end
    title(t, 'FontWeight','normal'); uprav('číslo vzorky n', 'signál'); ylim([-0.8 1.8]);
end
uloz(vystup, 'cv1-priemer');

%% CV2: vplyv okna
N = 50; Wn = 0.2; k = (0:N) - N/2;
h1 = Wn*sinc(Wn*k);  h1 = h1/sum(h1);  h2 = fir1(N, Wn);
figure('Color','w','Position',[50 50 900 620]); tiledlayout(2,1,'TileSpacing','compact');
nexttile; hold on;
plot(0:N, h1, '.-', 'Color', o, 'LineWidth', 1.5, 'MarkerSize', 13); plot(0:N, h2, '.-', 'Color', m, 'LineWidth', 1.5, 'MarkerSize', 13);
uprav('poradie koeficientu i', 'b_i'); legend({'orezaný sinc','sinc s Hammingovým oknom'}, 'Box','off');
nexttile; hold on; [H1,w] = freqz(h1,1,4096); H2 = freqz(h2,1,4096);
plot(w/pi, db(H1), 'Color', o, 'LineWidth', 2); plot(w/pi, db(H2), 'Color', m, 'LineWidth', 2);
uprav('normovaná frekvencia W (1 = f_s/2)', 'zisk [dB]'); ylim([-90 8]);
legend({'orezaný sinc','sinc s Hammingovým oknom'}, 'Box','off');
uloz(vystup, 'cv2-okno');

%% CV2: kde je medzná frekvencia
[H,w] = freqz(fir1(50,0.05), 1, 65536); H = abs(H); w = w/pi;
i3 = find(H < 1/sqrt(2), 1); iw = find(w >= 0.05, 1);
figure('Color','w','Position',[50 50 900 360]); hold on;
plot(w, H, 'Color', m, 'LineWidth', 2); 
plot(w([i3 iw]), H([i3 iw]), 'o', 'MarkerSize', 9, 'MarkerFaceColor', o, 'MarkerEdgeColor', 'w');
text(w(i3)+0.004, H(i3)+0.03, sprintf('pokles o 3 dB: W = %s', cis(w(i3),3)), 'FontSize', 12);
text(0.054, H(iw)+0.03, sprintf('zadané W_n = 0,05: zisk %s', cis(H(iw),2)), 'FontSize', 12);
uprav('normovaná frekvencia W (1 = f_s/2)', 'zisk'); xlim([0 0.2]); ylim([0 1.1]);
uloz(vystup, 'cv2-medzna');

%% CV3: póly, nuly a frekvenčná odozva
Wb = [0.2 0.4]; [b,a] = butter(3, Wb, 'bandpass');
figure('Color','w','Position',[50 50 900 420]); tiledlayout(1,2,'TileSpacing','compact');
nexttile; hold on; u = linspace(0,2*pi,400);
plot(cos(u), sin(u), 'Color', s); z = [1 1 1 -1 -1 -1]; p = roots(a);
plot(real(p), imag(p), 'x', 'Color', o, 'MarkerSize', 12, 'LineWidth', 2.5);
plot(z, 0*z, 'o', 'Color', m, 'MarkerSize', 11, 'LineWidth', 2.5);
for W = Wb, plot([0 cos(pi*W)], [0 sin(pi*W)], ':', 'Color', s, 'LineWidth', 1.2); text(1.06*cos(pi*W), 1.06*sin(pi*W), ['W = ' cis(W,1)], 'FontSize', 11); end
axis equal; uprav('Re(z)', 'Im(z)'); xlim([-1.35 1.5]); ylim([-1.3 1.45]);
legend({'jednotková kružnica','póly','nuly (trojnásobné)'}, 'Location','southoutside', 'Orientation','horizontal', 'Box','off');
nexttile; hold on; [H,w] = freqz(b,a,4096);
plot(w/pi, abs(H), 'Color', m, 'LineWidth', 2); yline(1/sqrt(2), '--', '0,707', 'Color', s, 'FontSize', 11);
uprav('normovaná frekvencia W (1 = f_s/2)', 'zisk'); ylim([0 1.1]);
uloz(vystup, 'cv3-poly');

%% CV3: stabilita, odozva na jednotkový impulz
figure('Color','w','Position',[50 50 900 320]); tiledlayout(1,3,'TileSpacing','compact'); n = 0:20;
for p = [0.8 1 1.1]
    nexttile; stem(n, p.^n, 'filled', 'Color', m, 'LineWidth', 1.5, 'MarkerSize', 5);
    uprav('n', 'y[n]'); title(['pól p = ' cis(p,1)], 'FontWeight','normal'); ylim([0 max(1.1, p^20*1.05)]);
end
uloz(vystup, 'cv3-stabilita');

%% CV3: hrany impulzu za FIR a IIR filtrom s rovnakou medznou frekvenciou
n = -60:160; imp = double(n >= 0 & n < 80); [bi,ai] = butter(5, 0.2);
wf = fzero(@(W) abs(gain1(fir1(60,W), 1, 0.2)) - 1/sqrt(2), [0.2 0.3]); bf = fir1(60, wf);
yf = filter(bf, 1, [imp zeros(1,30)]); yf = yf(31:end);          % oneskorenie 30 vzoriek odstránené
yi = filter(bi, ai, imp);
figure('Color','w','Position',[50 50 900 340]); tiledlayout(1,2,'TileSpacing','compact');
Y = {yf, yi}; mena = {'FIR s lineárnou fázou, posunutý späť o 30 vzoriek','IIR, Butterworth 5. rádu'};
for i = 1:2
    nexttile; hold on; plot(n, imp, 'Color', o, 'LineWidth', 1.2); plot(n, Y{i}, 'Color', m, 'LineWidth', 2);
    uprav('číslo vzorky n', 'signál'); title(mena{i}, 'FontWeight','normal'); ylim([-0.3 1.3]); xlim([-40 140]);
end
uloz(vystup, 'cv3-hrany');

%% CV4: harmonické zložky štvorca, píly a trojuholníka
k = 1:15; A = {4/pi./k.*mod(k,2), 2/pi./k, 8/pi^2./k.^2.*mod(k,2)}; mena = {'štvorec','píla','trojuholník'};
figure('Color','w','Position',[50 50 900 320]); tiledlayout(1,3,'TileSpacing','compact');
for i = 1:3
    nexttile; bar(k, A{i}/A{i}(1), 0.5, 'FaceColor', m, 'EdgeColor', 'none');
    uprav('násobok základnej frekvencie', 'pomerná amplitúda'); title(mena{i}, 'FontWeight','normal'); ylim([0 1.1]); xticks(1:2:15);
end
uloz(vystup, 'cv4-spektrum');

%% CV5: krok v tabuľke
T = round(127*sin(2*pi*(0:999)/1000));
figure('Color','w','Position',[50 50 900 360]); hold on;
for K = [20 100]
    i = mod((0:60)*K, 1000); c = m; if K == 100, c = o; end
    stairs(0:60, T(i+1), 'Color', c, 'LineWidth', 2);
end
uprav('číslo kroku', 'hodnota z tabuľky'); ylim([-140 190]); xlim([0 60]);
legend({'krok 20: 50 vzoriek na periódu','krok 100: 10 vzoriek na periódu'}, 'Orientation','horizontal', 'Location','north', 'Box','off');
uloz(vystup, 'cv5-krok');

%% CV5: zrkadlové obrazy vo výstupnom spektre
fs = 50; f1 = 10; ff = linspace(0, 130, 4000); fk = [f1 fs-f1 fs+f1 2*fs-f1 2*fs+f1];
figure('Color','w','Position',[50 50 900 340]); hold on;
plot(ff, abs(sinc(ff/fs)), '--', 'Color', s, 'LineWidth', 1.5);
stem(fk(1), abs(sinc(fk(1)/fs)), 'filled', 'Color', m, 'LineWidth', 3, 'MarkerSize', 8);
stem(fk(2:end), abs(sinc(fk(2:end)/fs)), 'filled', 'Color', o, 'LineWidth', 3, 'MarkerSize', 8);
xline(fs/2, ':', 'f_s/2', 'Color', s, 'FontSize', 12, 'LabelOrientation','horizontal');
uprav('frekvencia [kHz]', 'pomerná amplitúda'); ylim([0 1.15]);
legend({'pokles vplyvom schodov','žiadaný signál 10 kHz','obrazy okolo násobkov f_s = 50 kHz'}, 'Box','off');
uloz(vystup, 'cv5-obrazy');

%% Čísla do príkladov
Ts = 131e-6;
fprintf('CV1: fs = %.1f Hz, fs/2 = %.1f Hz\n', 1/Ts, 1/Ts/2);
fprintf('CV1: krok ADC %.3f mV, krok DAC %.2f mV\n', 3.3/4095*1e3, 3.3/255*1e3);
fprintf('CV1: SQNR 12 b %.1f dB, 8 b %.1f dB, 8 b pri 1 Vpp %.1f dB\n', 6.02*[12 8 8]+1.76+[0 0 20*log10(1/3.3)]);
fprintf('CV1: konvolúcia [%s]\n', num2str(conv([1 1 1 1]/4, [4 8])));
fprintf('CV1: pokles vplyvom schodov pri fs/10 %.3f, fs/4 %.3f, fs/2 %.3f\n', sinc([0.1 0.25 0.5]));
b = fir1(50,0.05); bs = sum(0.05*sinc(0.05*(-25:25)).*hamming(51)');
fprintf('CV2: stredný koef. pred normovaním %.4f, súčet %.4f, po %.7f, x2^20 = %d\n', 0.05, bs, b(26), round(b(26)*2^20));
fprintf('CV2: prechodové pásmo 6.6/50 = %.3f, útlm v zádržnom pásme %.1f dB\n', 6.6/50, -db(max(abs(H_stop(b,0.13)))));
fprintf('CV2: oneskorenie 25*Ts = %.3f ms\n', 25*Ts*1e3);
bi = round(b*2^20); fprintf('CV2: najväčší súčet %.3g (int32 %.3g, int64 %.3g)\n', sum(abs(bi))*2048*2^20, 2^31, 2^63);
fprintf('CV3: y = 0.1x + 0.9y: %s\n', num2str(filter(0.1,[1 -0.9],[1 0 0 0 0]), '%.4f '));
fs = 8000; fc = [1000 3000]; fprintf('CV3: predskreslenie pri fs 8000: %s Hz\n', num2str(fs/pi*tan(pi*fc/fs), '%.0f '));
[b,a] = butter(3,[0.05 0.1],'bandpass'); fprintf('CV3: najväčší |pól| %.4f, zisk v 0,05: double %.3f, single %.3f\n', max(abs(roots(a))), abs(gain1(b,a,0.05)), abs(gain1(double(single(b)),double(single(a)),0.05)));
[sos,g] = tf2sos(b,a); H = g; for i = 1:3, H = H*gain1(double(single(sos(i,1:3))), double(single(sos(i,4:6))), 0.05); end
fprintf('CV3: kaskáda SOS v single: %.3f\n', abs(H));
fprintf('CV4: píla 40 Hz: krok %.2f us, pri 98 us %.2f Hz (%.2f %%); 100 -> 102 us, 40 krokov: %.1f Hz\n', 1e6/40/256, 1e6/98/256, (1e6/98/256/40-1)*100, 1e6/102/40);
fprintf('CV5: obraz 39,6 kHz voči 0,4 kHz pri fs 40 kHz: %.4f = %.1f dB\n', sinc(39.6/40)/sinc(0.4/40), db(sinc(39.6/40)/sinc(0.4/40)));
fprintf('CV5: 32-bitový akumulátor pri fs 40 kHz: %.2f uHz\n', 4e4/2^32*1e6);
th = 2*pi*400/40000; y = filter(sin(th), [1 -2*cos(th) 1], [1 zeros(1,199)]); fprintf('CV5: oscilátor 2cos = %.6f, odchýlka od sínusu %.1e\n', 2*cos(th), max(abs(y - sin(th*(1:200)))));
b = fir1(40, 500/4000); [H,w] = freqz(b,1,65536); w = w/pi*4000; fprintf('CV6: FIR 40, 500 Hz, fs 8000: zisk v 500 Hz %.3f, -3 dB pri %.0f Hz, prechod 6.6/40 = %.3f -> %.0f Hz\n', interp1(w,abs(H),500), w(find(abs(H)<1/sqrt(2),1)), 6.6/40, 6.6/40*4000);
fc = fzero(@(f) abs(gain1(fir1(40, f/4000), 1, 500/4000)) - 1/sqrt(2), [500 700]); fprintf('CV6: pre -3 dB pri 500 Hz treba navrhnúť %.0f Hz\n', fc);

% šum, pretečenie, jeden pól, interpolácia v tabuľke
r = randn(1,1e6); fprintf('CV1: šum po priemere zo 4: 1/%.2f, zo 100: 1/%.2f\n', 1/std(filter(ones(1,4)/4,1,r)), 1/std(filter(ones(1,100)/100,1,r)));
[H,w] = freqz([1 1 1 1]/4, 1, 65536); H = abs(H); fprintf('CV1: priemer zo 4: najväčší zisk nad fs/4 %.3f (%.1f dB)\n', max(H(w>pi/2)), db(max(H(w>pi/2))));
b = fir1(50,0.05); fprintf('CV2: súčet |b| = %.4f\n', sum(abs(b)));
for q = [19 20], S = 2048*sum(abs(round(b*2^q))); fprintf('CV2: 2048 * súčet |b*2^%d| = %.4g, int32 max %.4g, zmestí sa: %d\n', q, S, 2^31-1, S <= 2^31-1); end
a = 0.9; fa = -log(a)/(2*pi); fp = acos(1-(1-a)^2/(2*a))/(2*pi);
fprintf('CV3: pól 0,9: časová konštanta %.2f vzorky, pri 8 kHz fc = %.1f Hz (presne %.1f Hz)\n', -1/log(a), 8000*fa, 8000*fp);
fprintf('CV3: pre fc = 50 Hz pri fs = 8 kHz je pól %.4f\n', exp(-2*pi*50/8000));
fprintf('CV3: FIR: pred hranou %.3f, maximum %.3f; IIR: pred hranou %.3f, maximum %.3f\n', min(yf(n<0)), max(yf), min(yi(n<0)), max(yi));
x = (0:999999)/1e6;
for N = [64 1000]
    T = 127*sin(2*pi*(0:N)/N); i = floor(x*N); d = x*N - i; y = 127*sin(2*pi*x);
    fprintf('CV5: tabuľka %d: najväčšia chyba bez interpolácie %.3f, s interpoláciou %.4f\n', N, max(abs(y - T(i+1))), max(abs(y - (T(i+1).*(1-d) + T(i+2).*d))));
end
fprintf('CV5: pokles signálu vplyvom schodov: fs/5 %.3f (%.2f dB), fs/100 %.5f\n', sinc(0.2), db(sinc(0.2)), sinc(0.01));

function uprav(xl, yl)
    xlabel(xl); ylabel(yl); grid on; box off;
    set(gca, 'FontSize', 12, 'GridAlpha', 0.12, 'XColor', [.3 .3 .3], 'YColor', [.3 .3 .3]);
end
function uloz(priecinok, meno)
    for ax = findobj(gcf, 'Type', 'axes')'         % desatinná čiarka v popisoch osí
        for c = 'XY'
            set(ax, [c 'TickMode'], 'auto'); drawnow; v = get(ax, [c 'Tick']);
            set(ax, [c 'TickLabel'], strrep(string(v), '.', ','));
        end
    end
    exportgraphics(gcf, fullfile(priecinok, [meno '.png']), 'Resolution', 130);
end
function t = cis(x, d), t = strrep(sprintf('%.*f', d, x), '.', ','); end
function H = H_stop(b, W), [H,w] = freqz(b,1,16384); H = H(w/pi > W); end
function h = gain1(b, a, W), z = exp(-1i*pi*W); h = polyval(fliplr(b), z) / polyval(fliplr(a), z); end
