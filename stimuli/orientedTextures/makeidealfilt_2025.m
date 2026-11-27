function The_Filter = makeidealfilt_2025(Image_Size, InRadius, OutRadius, DC)
%MAKEIDEALFILT Create a 2D ideal bandpass filter (modern vectorized version)
%
%   The_Filter = makeidealfilt(Image_Size, InRadius, OutRadius, DC)
%
%   Creates a 2D ideal band-pass filter in the Fourier domain.
%   The filter passes frequencies between InRadius and OutRadius.
%
%   Inputs:
%       Image_Size - size of the (square) filter (must be even)
%       InRadius   - inner cutoff frequency (for high-pass)
%       OutRadius  - outer cutoff frequency (for low-pass)
%       DC         - (optional) DC value at center (default = 0)
%
%   Output:
%       The_Filter - 2D matrix of size [Image_Size, Image_Size]
%
%   Example:
%       F = makeidealfilt(256, 20, 80, 1);
%       imagesc(F); axis image; colormap gray;
%
%   Author: JMG et al. (original, 1997)
%   Modernized: ChatGPT (2025)
%

    if nargin < 4, DC = 0; end
    if mod(Image_Size,2) ~= 0
        error('Image_Size must be even.');
    end

    % half-pixel offset reproduces the quadrant tiling geometry
    [x, y] = meshgrid(0:Image_Size-1, 0:Image_Size-1);
    cx = Image_Size/2 + 0.5;
    cy = Image_Size/2 + 0.5;

    % scale factor so that the ring occupies same fraction of array
    scale = (Image_Size/2 + 1) / (Image_Size/2);
    r = sqrt(((x - cx)*scale).^2 + ((y - cy)*scale).^2);

    NyquistLimit = Image_Size/2 + 1;
    Nyquist_Filter = double(r <= NyquistLimit);

    LP_Filter = double(r <= OutRadius + 1);   % +1 mimics integer loop extent
    HP_Filter = double(r >= InRadius);
    The_Filter = LP_Filter .* HP_Filter .* Nyquist_Filter;

    % set DC
    The_Filter(round(cy), round(cx)) = DC;
end