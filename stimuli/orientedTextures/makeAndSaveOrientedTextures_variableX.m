%% Oriented texture generation for 2x2x2 design (AX/BX)
clear all

% Base stimulus folder
baseStimDir = '/Users/zhussain1/Dropbox/Research/Ongoing/preexposureLearning/code/stimuli/tmp';

% Design factors
refs   = 30;
bands  = 30;
sfHigh = 4;
sfLow  = 2;

n      = ;
sz     = 256;
xref   = 90;
bandx  = 80;
xmult  = 1;

% Seed for reproducibility
seed = randi(1e6);
disp(['Seed used: ', num2str(seed)]);
rng(seed);

cond = 1;

for rIdx = 1:length(refs)
    for bandIdx = 1:length(bands)
        for fIdx = 1:length(sfHigh)

            ref    = refs(rIdx);
            bandab = bands(bandIdx);
            f2     = sfHigh(fIdx);

            folderName  = sprintf('s%d_ref%d_band%d_f2_%d_xband%d_variable_x', cond, ref, bandab, f2, bandx);
            folderName2 = sprintf('s%d_variable_x', cond);
           
            stimDir  = fullfile(baseStimDir, folderName);
            stimDir2 = fullfile(baseStimDir, folderName2);

            if ~exist(stimDir, 'dir')
                mkdir(stimDir);
            end

            if ~exist(stimDir2, 'dir')
                mkdir(stimDir2);
            end

            % Reference orientations
            aref = ref;
            bref = 180 - ref;

            % Orientation ranges
            a1 = aref - bandab/2; a2 = aref + bandab/2;
            b1 = bref - bandab/2; b2 = bref + bandab/2;
            x1 = xref - bandx/2;  x2 = xref + bandx/2;

            % Filters
            bpfilt = bpfilter(sfLow, f2, sz);
            afilt  = ofilter(a1, a2, sz);
            bfilt  = ofilter(b1, b2, sz);
            xfilt  = ofilter(x1, x2, sz);

            % Pre-allocate arrays
            nz      = zeros(sz, sz, n);
            bpnoise = zeros(sz, sz, n);
            aMat    = zeros(sz, sz, n);
            bMat    = zeros(sz, sz, n);
            xMat    = zeros(sz, sz, n);

            % Generate textures
            for i = 1:n

                % Generate A/B base noise
                nz(:,:,i)      = noise2d(sz, 1, -1, 1);
                bpnoise(:,:,i) = bpimage(nz(:,:,i), bpfilt);

                % Generate A
                aMat(:,:,i) = bpimage(bpnoise(:,:,i), afilt);
                aMat(:,:,i) = aMat(:,:,i) - mean(aMat(:,:,i), 'all');
                aMat(:,:,i) = aMat(:,:,i) / sqrt(mean(aMat(:,:,i).^2, 'all'));

                % Generate B
                bMat(:,:,i) = bpimage(bpnoise(:,:,i), bfilt);
                bMat(:,:,i) = bMat(:,:,i) - mean(bMat(:,:,i), 'all');
                bMat(:,:,i) = bMat(:,:,i) / sqrt(mean(bMat(:,:,i).^2, 'all'));

                % Generate a novel X for this iteration
                nzX = noise2d(sz, 1, -1, 1);
                bpX = bpimage(nzX, bpfilt);
                xMat(:,:,i) = bpimage(bpX, xfilt);
                xMat(:,:,i) = xMat(:,:,i) - mean(xMat(:,:,i), 'all');
                xMat(:,:,i) = xMat(:,:,i) / sqrt(mean(xMat(:,:,i).^2, 'all'));

                % Save component images
                imwrite(Scale(aMat(:,:,i)), fullfile(stimDir, sprintf('A_%d.jpg', i)), 'jpg');
                imwrite(Scale(bMat(:,:,i)), fullfile(stimDir, sprintf('B_%d.jpg', i)), 'jpg');
                imwrite(Scale(xMat(:,:,i)), fullfile(stimDir, sprintf('X_%d.jpg', i)), 'jpg');

                % Save compound images
                imwrite(Scale(aMat(:,:,i) + xmult*xMat(:,:,i)), fullfile(stimDir, sprintf('AX_%d.jpg', i)), 'jpg');
                imwrite(Scale(bMat(:,:,i) + xmult*xMat(:,:,i)), fullfile(stimDir, sprintf('BX_%d.jpg', i)), 'jpg');

                imwrite(Scale(aMat(:,:,i) + xmult*xMat(:,:,i)), fullfile(stimDir2, sprintf('AX_%d.jpg', i)), 'jpg');
                imwrite(Scale(bMat(:,:,i) + xmult*xMat(:,:,i)), fullfile(stimDir2, sprintf('BX_%d.jpg', i)), 'jpg');

                % Optional: also save X into stimDir2
                imwrite(Scale(xMat(:,:,i)), fullfile(stimDir2, sprintf('X_%d.jpg', i)), 'jpg');
            end

            disp(['Saved condition s', num2str(cond), ...
                  ': ref=', num2str(ref), ...
                  ', band=', num2str(bandab), ...
                  ', f2=', num2str(f2)]);

            cond = cond + 1;
        end
    end
end