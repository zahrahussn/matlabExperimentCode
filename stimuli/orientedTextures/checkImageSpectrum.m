%I = im2double(imread('your_image.png'));
F = fft2(im1.nz1);
Fc = fftshift(F);

% Magnitude spectrum
figure; imagesc(log(1 + abs(Fc))); colormap gray; axis image;
title('Magnitude Spectrum');

% Phase spectrum
figure; imagesc(angle(Fc)); colormap gray; axis image;
title('Phase Spectrum');

% Power spectrum
figure; imagesc(log(1 + abs(Fc).^2)); colormap gray; axis image;
title('Power Spectrum');

[M, N] = size(im1.nz1);
cx = (N + 1)/2;
cy = (M + 1)/2;
[x, y] = meshgrid(1:N, 1:M);
r = sqrt((x - cx).^2 + (y - cy).^2);  % distance from center in pixels

% 2D Fourier transform
F = fftshift(fft2(im1.nz1));
mag = abs(F);           % magnitude spectrum

% Convert radius to cycles per image
% Each pixel from center corresponds to cycles/image = r / N * N = r (normalized below)
fx = (x - cx)/N;       % cycles/pixel along x
fy = (y - cy)/M;       % cycles/pixel along y
f_cpi = sqrt(fx.^2 + fy.^2) * N;   % radial frequency in cycles per image
