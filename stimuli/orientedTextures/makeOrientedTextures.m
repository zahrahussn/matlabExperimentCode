% make oriented textures by filtering bandlimited noise between specified
% orientation bands
clear all
stimDir = '/Users/zhussain1/Dropbox/Research/Ongoing/preexposureLearning/code/stimuli/s1';

% stim labels
% s1 = 2-4, ref 20, band 10, 
% s2 = 2-4, ref 30, band 10,
% s3 = 2-4, ref 20, band 30
% s4 = 2-4, ref 30, band 30
% s5 = 2-8, ref 20, band 10
% s6 = 2-8, ref 30, band 10
% s7 = 2-8, ref 20, band 30
% s8 = 2-8, ref 30, band 30

% refs = [20, 30];
% bands = [10, 30]; 
% sfcutoff = [4,8]; 

% parameters
sz = 256; % image size
n  = 5;  % number of samples
f1 = 2;  % low spatial frequency cutoff       
f2 = 4;  % high spatial frequency cutoff       

% orientation bands (degrees)
ref = 20;
bandab = 10;
aref = ref;% 30
bref = 180-ref; % 150
xref = 90;
bandx  = 80;% 60

a1 = aref - bandab/2;  a2 = aref + bandab/2;
b1 = bref - bandab/2;  b2 = bref + bandab/2;
x1 = xref - bandx/2;   x2 = xref + bandx/2;
params = [a1,a2,x1,x2,b1,b2]

% define filters
bpfilt=bpfilter(f1, f2, sz); % bandpass filter
% orientation filters 
afilt=ofilter(a1, a2, sz);
bfilt=ofilter(b1, b2, sz);
xfilt=ofilter(x1, x2, sz);

% make Gaussian noise, and filter between 2-4 cpd for bandpass noise; then
% apply the orientation filters
seed = randi(1e6);  % random seed for this session
% seed = 1;
disp(['Seed used: ', num2str(seed)]);
rng(seed);

for i = 1:n
    nz(:,:, i)=noise2d(sz, 1, -1, 1);
    bpnoise(:, :, i)=bpimage(nz(:, :, i), bpfilt);

    a(:, :, i)=bpimage(bpnoise(:, :, i), afilt);
    b(:, :, i)=bpimage(bpnoise(:, :, i), bfilt);
    x(:, :, i)=bpimage(bpnoise(:, :, i), xfilt);

end
% %show images
% for i = 1:n
% figure;imshow(Scale([a(:, :, i), b(:, :, i), x(:, :, i), a(:, :, i)+x(:, :, i), b(:, :, i)+x(:, :, i)]))
% end

%imgs = {};

% for i = 1:n
%     imgs{end+1} = Scale(a(:,:,i));
%     imgs{end+1} = Scale(b(:,:,i));
%     imgs{end+1} = Scale(x(:,:,i));
%     imgs{end+1} = Scale(a(:,:,i) + x(:,:,i));
%     imgs{end+1} = Scale(b(:,:,i) + x(:,:,i));
% end
% 
% % Convert to montage-style tile
% tiledImg = imtile(imgs, 'GridSize', [n 5], 'BorderSize', 0);

% Show with no axes
% figure;
% imshow(tiledImg, 'Border', 'tight');  
% axis off;


% save images
 for i = 1:n
%     imwrite(Scale(a(:,:,i)),     fullfile(stimDir, sprintf('A_%d.png',  i)), 'PNG');
%     imwrite(Scale(b(:,:,i)),     fullfile(stimDir, sprintf('B_%d.png',  i)), 'PNG');
%     imwrite(Scale(x(:,:,i)),     fullfile(stimDir, sprintf('X_%d.png',  i)), 'PNG');
    imwrite(Scale(a(:,:,i)+x(:,:,i)), fullfile(stimDir, sprintf('AX_%d.jpg', i)), 'jpg');
    imwrite(Scale(b(:,:,i)+x(:,:,i)), fullfile(stimDir, sprintf('BX_%d.jpg', i)), 'jpg');
end


