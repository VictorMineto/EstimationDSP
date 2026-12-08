% Non-parametric spectral estimation: reproducible experiments.
clear; close all; clc;
rng(42);
NbPoints = 1024;
ecarttype = 1;
n = 0:NbPoints-1;
nu = (-floor(NbPoints/2):ceil(NbPoints/2)-1)' / NbPoints;
a = [1 1.4 0.981]; b = 1;
M = 16; h = [0.1 0.2 0.4 0.2 0.1];
colors = [0.12 0.55 0.40; 0.12 0.38 0.65; 0.85 0.40 0.12];
names = {'Correlogram','Periodogram','Smoothed periodogram'};
toDb = @(x) 10*log10(max(x,eps));
set(0,'DefaultFigureColor','w');
set(0,'DefaultAxesFontSize',11);
if ~exist('results','dir'), mkdir('results'); end

%% 2. Signal generation and theoretical spectrum
bruit = Initbruit(NbPoints, ecarttype);
% Discard the initial transient for the AR(2) realization.
u = Initbruit(NbPoints+1500,ecarttype);
y = Initsignal(u,a,b);
signal = y(1501:end);
poles = roots(a);
nu_max = acos(-a(2)*(1+a(3))/(4*a(3))) / (2*pi);
DSP_theorique = ecarttype^2 * Gain_Filtre(a,b,NbPoints);
fprintf('Resonance frequency: %.8f cycles/sample\n',nu_max);
disp('Poles:'); disp(poles);
fprintf('White noise mean %.4f, variance %.4f\n',mean(bruit),var(bruit));
figure('Name','Signals','Position',[100 100 1000 550]);
subplot(2,1,1); plot(n,bruit); title('Gaussian white noise'); ylabel('Amplitude'); grid on;
subplot(2,1,2); plot(n,signal); title('AR(2) realization'); xlabel('Sample'); ylabel('Amplitude'); grid on;
print(gcf,'results/signals.png','-dpng','-r150');

%% 3. Spectral estimation
[C,R] = Correlo(bruit,M);
P = Periodo(bruit); S = Periodolisse(bruit,h);
white = [C(:),P(:),S(:)];
white_db = toDb(white); white_db(white<=0) = NaN;
figure('Name','White noise','Position',[100 100 1000 650]);
subplot(2,1,1); stem(-M:M,R); xlabel('Lag'); ylabel('Autocorrelation'); grid on;
subplot(2,1,2); hold on;
for j=1:3
    plot(nu,white_db(:,j),'Color',colors(j,:),'LineWidth',0.9);
end
plot(nu,10*log10(ecarttype^2)*ones(size(nu)),'--k','LineWidth',1.5);
legend([names,{'Theory'}],'Location','southoutside');
xlabel('Normalized frequency (cycles/sample)'); ylabel('PSD (dB)'); xlim([-0.5 0.5]); grid on;
print(gcf,'results/white_noise.png','-dpng','-r150');

est = [Correlo(signal,M),Periodo(signal),Periodolisse(signal,h)];
db = toDb(est); db(est<=0) = NaN;
theory = toDb(DSP_theorique);
v = [db(:); theory(:)]; v = v(isfinite(v));
yl = [floor(min(v)/5)*5,ceil(max(v)/5)*5];
figure('Name','AR(2) spectral estimates','Position',[100 50 1100 800]);
for j=1:3
    subplot(3,1,j); hold on;
    plot(nu,db(:,j),'Color',colors(j,:),'LineWidth',0.9);
    plot(nu,theory,'--k','LineWidth',1.3);
    title(names{j}); ylabel('PSD (dB)');
    xlim([-0.5 0.5]); ylim(yl); grid on; box off;
    legend('Estimate','Theory','Location','northeast');
end
xlabel('Normalized frequency (cycles/sample)');
print(gcf,'results/ar2_spectra.png','-dpng','-r150');

%% 4. Monte Carlo bias and variance
N_values = [128 256 512 1024];
biais_all = zeros(4,3); variance_all = zeros(4,3);
for j=1:4
    [biais_all(j,:),variance_all(j,:)] = BiaisVar(N_values(j));
end
disp('Bias:'); disp(biais_all);
disp('Variance:'); disp(variance_all);
csvwrite('results/monte_carlo.csv',[N_values(:),biais_all,variance_all]);
figure('Name','Bias and variance','Position',[100 100 1100 500]);
subplot(1,2,1); hold on;
for j=1:3
    semilogx(N_values,biais_all(:,j),'-o','Color',colors(j,:),'LineWidth',1.5);
end
set(gca,'XScale','log','XTick',N_values); grid on;
xlabel('Samples'); ylabel('Bias'); title('Monte Carlo bias');
legend(names,'Location','best');
subplot(1,2,2);
for j=1:3
    loglog(N_values,variance_all(:,j),'-o','Color',colors(j,:),'LineWidth',1.5); hold on;
end
set(gca,'XTick',N_values); grid on;
xlabel('Samples'); ylabel('Variance'); title('Monte Carlo variance');
print(gcf,'results/bias_variance.png','-dpng','-r150');
drawnow;
