function dspperiodol = Periodolisse(signal, h)
    dspperiodo = Periodo(signal);
    h = h(:);
    assert(mod(length(h),2)==1 && length(h)<=length(signal));
    L = floor(length(h)/2);
    P = [dspperiodo(end-L+1:end); dspperiodo; dspperiodo(1:L)];
    dspperiodol = conv(P, h, 'valid');
end
