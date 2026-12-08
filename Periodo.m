function dspperiodo = Periodo(signal)
    signal = signal(:);
    N = length(signal);
    dspperiodo = fftshift(abs(fft(signal)).^2 / N);
end
