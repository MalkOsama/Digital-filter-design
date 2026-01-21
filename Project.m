%% Part 1: Spectral Estimation
clear;
close all;

%% Step 1: Read audio
[Y, Fs] = audioread('fayrouz.mp3');  % Fs = 32 kHz

%% Step 2: Capture 3 seconds from the middle
N_total = length(Y);
start_sample = round(N_total / 2 - 1.5 * Fs);
end_sample = round(N_total / 2 + 1.5 * Fs);
X = Y(start_sample:end_sample, 1);
%% Step 3: Plot audio signal vs time
n = 0:length(X)-1;
t = n / Fs;

figure;
plot(t, X);
xlabel('Time (secs)');
ylabel('Amplitude');
title('Original Audio Signal');
grid on;
% Malak - DSP Project
%% Step 4: Generate 15.2 kHz interference (Amplitude = 1.8)
tone_freq = 15.2e3;  % 15.2 kHz
A = 1.8;
x_interference = A * cos(2 * pi * tone_freq * t)';  % Column vector

%% Step 5: Add interference and listen
X_total = X + x_interference;

fprintf("Playing original signal...\n");
sound(X, Fs);
pause(4);

fprintf("Playing signal with interference...\n");
sound(X_total, Fs);
pause(4);

% Welch PSD estimation parameters
nfft = 4096;
window_size = 2048;
overlap = window_size / 2;

% Welch PSD with different window types
[pxx_rect, f_rect] = pwelch(X_total, rectwin(window_size), overlap, nfft, Fs);
[pxx_hamm, f_hamm] = pwelch(X_total, hamming(window_size), overlap, nfft, Fs);
[pxx_hann, f_hann] = pwelch(X_total, hann(window_size), overlap, nfft, Fs);
[pxx_black, f_black] = pwelch(X_total, blackman(window_size), overlap, nfft, Fs);

% Plot PSD with rectangular window
figure;
plot(f_rect, 10*log10(pxx_rect));
xlabel('Frequency (Hz)');
ylabel('Power/Frequency (dB/Hz)');
title('Welch PSD Estimate (Rectangular Window)');
grid on;

% Effect of FFT size
fft_sizes = [1024, 2048, 4096, 8192];
figure;
for i = 1:length(fft_sizes)
    [pxx, f] = pwelch(X_total, hamming(window_size), overlap, fft_sizes(i), Fs);
    subplot(2,2,i);
    plot(f, 10*log10(pxx));
    title(['FFT Size = ', num2str(fft_sizes(i))]);
    xlabel('Frequency (Hz)');
    ylabel('Power (dB/Hz)');
    grid on;
end

% Effect of Window Size
window_sizes = [512, 1024, 2048, 4096];
figure;
for i = 1:length(window_sizes)
    [pxx, f] = pwelch(X_total, hamming(window_sizes(i)), window_sizes(i)/2, nfft, Fs);
    subplot(2,2,i);
    plot(f, 10*log10(pxx));
    title(['Window Size = ', num2str(window_sizes(i))]);
    xlabel('Frequency (Hz)');
    ylabel('Power (dB/Hz)');
    grid on;
end

% Effect of Window Type
windows = {@rectwin, @hamming, @hann, @blackman};
labels = {'Rectangular', 'Hamming', 'Hann', 'Blackman'};
figure;
for i = 1:4
    [pxx, f] = pwelch(X_total, windows{i}(window_size), overlap, nfft, Fs);
    subplot(2,2,i);
    plot(f, 10*log10(pxx));
    title([labels{i}, ' Window']);
    xlabel('Frequency (Hz)');
    ylabel('Power (dB/Hz)');
    grid on;
end

% Effect of Overlap
overlaps = [0, window_size/4, window_size/2, window_size*0.75];
figure;
for i = 1:length(overlaps)
    [pxx, f] = pwelch(X_total, hamming(window_size), overlaps(i), nfft, Fs);
    subplot(2,2,i);
    plot(f, 10*log10(pxx));
    title(['Overlap = ', num2str(100 * overlaps(i) / window_size), '%']);
    xlabel('Frequency (Hz)');
    ylabel('Power (dB/Hz)');
    grid on;
end
audiowrite('original_with_noise.wav', X_total, Fs);

%Part2


%% Load the interfered audio
% [audio_with_interference, Fs] = audioread('original_with_noise.wav.mp3');
% % N_total = length(Y);
% % start_sample = round(N_total / 2 - 1.5 * Fs);
% % end_sample = round(N_total / 2 + 1.5 * Fs);
% % X = Y(start_sample:end_sample, 1);
% % % Normalize
% audio_with_interference = audio_with_interference / max(abs(audio_with_interference));

% % Extracting the filter coefficients
% [b, a] = tf(Butterworth);
% 
% % Applying the filter
% filteredAudio = filter(b, a, audioWInterference);
% 
% figure;
% [PSD_after, freqVec] = pwelch(filteredAudio);
% plot(freqVec / 1000, 10 * log10(PSD_after), 'LineWidth', 1.5);
% xlabel('Frequency (kHz)');
% ylabel('PSD (dB/Hz)');
% title('Frequency Spectrum After Filtering');
% grid on;
% 
% disp('Playing filtered audio...');
% sound(filteredAudio, Fs);


%% Load filters
FilterA = Butterworth();          % Butterworth IIR
FilterB = Kaiser();               % Kaiser FIR
FilterC = LPF_Equirripple();      % Equiripple FIR

% Extract coefficients
[bA, aA] = tf(FilterA);
[bB, aB] = tf(FilterB);
[bC, aC] = tf(FilterC);

%% Apply and save Filter A (Butterworth IIR)
filtered_A = filter(bA, aA, audio_with_interference);
audiowrite('filtered_butterworth.wav', filtered_A, Fs);
disp('Playing Filter A: Butterworth');
sound(filtered_A, Fs);
pause(length(filtered_A)/Fs + 1);

% PSD Plot
[pxxA, fA] = pwelch(filtered_A, hamming(2048), 1024, 4096, Fs);
figure;
plot(fA, 10*log10(pxxA));
xlabel('Frequency (Hz)');
ylabel('Power (dB/Hz)');
title('PSD After Butterworth Filtering');
grid on;

%% Apply and save Filter B (Kaiser FIR)
filtered_B = filter(bB, aB, audio_with_interference);
audiowrite('filtered_kaiser.wav', filtered_B, Fs);
disp('Playing Filter B: Kaiser FIR');
sound(filtered_B, Fs);
pause(length(filtered_B)/Fs + 1);

% PSD Plot
[pxxB, fB] = pwelch(filtered_B, hamming(2048), 1024, 4096, Fs);
figure;
plot(fB, 10*log10(pxxB));
xlabel('Frequency (Hz)');
ylabel('Power (dB/Hz)');
title('PSD After Kaiser FIR Filtering');
grid on;

%% Apply and save Filter C (Equiripple FIR)
filtered_C = filter(bC, aC, audio_with_interference);
audiowrite('filtered_equiripple.wav', filtered_C, Fs);
disp('Playing Filter C: Equiripple FIR');
sound(filtered_C, Fs);
pause(length(filtered_C)/Fs + 1);

% PSD Plot
[pxxC, fC] = pwelch(filtered_C, hamming(2048), 1024, 4096, Fs);
figure;
plot(fC, 10*log10(pxxC));
xlabel('Frequency (Hz)');
ylabel('Power (dB/Hz)');
title('PSD After Equiripple FIR Filtering');
grid on;
