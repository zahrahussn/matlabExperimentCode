function [images, seed] = makebpnoise_zh(sz, n, f1, f2)
%MAKEBPNOISE Generates square band-pass noise textures.
%
%   [images, seed] = makebpnoise(sz, n, f1, f2)
%
%   Inputs:
%       sz - size of each square image in pixels (default 256)
%       n  - number of images to generate (default 1)
%       f1 - lower cut-off frequency (default 2)
%       f2 - upper cut-off frequency (default 4)
%
%   Outputs:
%       images - 3D array of size [sz x sz x n]
%       seed   - random seed used for reproducibility

    % Set default arguments if missing
    if nargin < 1 || isempty(sz), sz = 256; end
    if nargin < 2 || isempty(n), n = 1; end
    if nargin < 3 || isempty(f1), f1 = 2; end
    if nargin < 4 || isempty(f2), f2 = 4; end

    % Validate inputs
    if ~isscalar(sz) || ~isscalar(n) || ~isscalar(f1) || ~isscalar(f2)
        error('All inputs must be scalar values.');
    end

    % Seed for reproducibility
    seed = sum(100*clock);  
    %rng(seed);  % modern MATLAB random number generator

    % Create band-pass filter
    filt = makeidealfilt(sz, f1, f2, 0);

    % Preallocate images array
    images = zeros(sz, sz, n);

    for i = 1:n
        % Generate raw noise
        nz = cliprandn(sz, 2);  % assumes cliprandn generates sz x sz matrix

        % Apply band-pass filter
        temp = real(ifft2(fft2(nz) .* ifftshift(filt)));

        % Normalize to fixed variance
        temp = temp * sqrt(0.1 / stdm(temp)^2);

        % Store in 3D array
        images(:, :, i) = temp;

        % Display the image
        figure; imshow(Scale(temp));
    end
end
