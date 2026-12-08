function gain = Gain_Filtre(a, b, Nbpoints)
    A = fft(a(:), Nbpoints);
    B = fft(b(:), Nbpoints);
    gain = fftshift(abs(B ./ A).^2);
end
