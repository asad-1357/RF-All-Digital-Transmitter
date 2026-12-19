
%% CARRIER SPECTRUM ANALYSIS
% Uses the latest transmitter output from main_transmitter.m

if ~exist('tx','var') || ~exist('fs','var') || ~exist('fc','var')
    error('Run main_transmitter.m first.');
end

L = length(tx);
Nfft = 2^nextpow2(max(4096,L));

window = 0.5 - 0.5*cos(2*pi*(0:L-1)'/(L-1));

spectrum = fftshift(fft(tx.*window,Nfft));

PSD = abs(spectrum).^2/(fs*sum(window.^2));
PSD_dB = 10*log10(PSD + eps);

frequency = (-Nfft/2:Nfft/2-1)'*(fs/Nfft);

% Locate positive and negative carrier frequencies
[~, posIndex] = min(abs(frequency-fc));
[~, negIndex] = min(abs(frequency+fc));

% Examine a 200 MHz region around each carrier
bandwidth = 200e6;

posMask = abs(frequency-fc) <= bandwidth;
negMask = abs(frequency+fc) <= bandwidth;

fprintf('\nCARRIER SPECTRUM ANALYSIS\n');
fprintf('------------------------\n');
fprintf('Carrier frequency = %.2f MHz\n',fc/1e6);

fprintf('PSD at +carrier = %.2f dB/Hz\n',PSD_dB(posIndex));
fprintf('PSD at -carrier = %.2f dB/Hz\n',PSD_dB(negIndex));

fprintf('Maximum near +carrier = %.2f dB/Hz\n', ...
    max(PSD_dB(posMask)));

fprintf('Maximum near -carrier = %.2f dB/Hz\n', ...
    max(PSD_dB(negMask)));

% Plot the spectrum around both carrier regions
figure;

plot(frequency/1e6,PSD_dB);
grid on;
xlabel('Frequency (MHz)');
ylabel('PSD (dB/Hz)');
title('RF Spectrum Around Carrier');

xlim([(fc-200e6)/1e6 (fc+200e6)/1e6]);

figure;

plot(frequency/1e6,PSD_dB);
grid on;
xlabel('Frequency (MHz)');
ylabel('PSD (dB/Hz)');
title('RF Spectrum Around Negative Carrier');

xlim([(-fc-200e6)/1e6 (-fc+200e6)/1e6]);
