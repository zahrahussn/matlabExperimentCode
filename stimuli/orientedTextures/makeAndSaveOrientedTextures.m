%% Oriented texture generation for 2x2x2 design (AX/BX)
clear all

Scale = @(x) (x-min(x(:)))./(max(x(:))-min(x(:)));

% Base stimulus folder
baseStimDir = '/Users/zhussain1/Dropbox/Research/Ongoing/preexposureLearning/code/stimuli/E2';

%% Experiment selection
experiment = 'E2';   % 'E1' or 'E2'

switch experiment

    case 'E1'
        refs   = 30;
        sep    = 10;       % not used in E1
        bands  = 30;
        sfHigh = 4;
        sfLow  = 2;

        n      = 30;
        sz     = 256;
        xref   = 90;
        bandx  = 80;
        xmult  = 1;

    case 'E2'
        refs   = 45;
        sep    = [10, 15, 20];
        bands  = sep - 2;
        sfHigh = 8;
        sfLow  = 2;

        n      = 3;
        sz     = 256;
        bandx  = 30;
        abmult = 0.25;
        xmult  = 1;

    otherwise
        error('Unknown experiment');
end

%% Seed for reproducibility
seed = randi(1e6);
seed=12345;
disp(['Seed used: ', num2str(seed)]);
rng(seed);

cond = 1;

%% Loop over conditions
for rIdx = 1:length(refs)
    for sIdx = 1:length(sep)
        for fIdx = 1:length(sfHigh)

            ref    = refs(rIdx);
            thisSep = sep(sIdx);
            bandab = bands(sIdx);
            f2     = sfHigh(fIdx);

           folderName = sprintf('%s_s%d_ref%d_sep%d_band%d_f2_%d_xbandflank%d_abmult%.2f_xmult%.2f', ...
    experiment, cond, ref, thisSep, bandab, f2, 2*bandx, abmult, xmult);

            stimDir = fullfile(baseStimDir, folderName);

            if ~exist(stimDir, 'dir')
                mkdir(stimDir);
            end

            %% Orientation centres
            switch experiment

                case 'E1'
                    aref = ref;
                    bref = 180-ref;

                case 'E2'
                   aref = ref - thisSep/2;
                   bref = ref + thisSep/2;

                    % Orthogonal transfer
                    apref = mod(aref+90,180);
                    bpref = mod(bref+90,180);
            end

            %% Orientation ranges
            a1 = aref-bandab/2;
            a2 = aref+bandab/2;
            b1 = bref-bandab/2;
            b2 = bref+bandab/2;

            %% Filters
            bpfilt = bpfilter(sfLow, f2, sz);
            afilt  = ofilter(a1, a2, sz);
            bfilt  = ofilter(b1, b2, sz);

            if strcmp(experiment,'E1')

                x1 = xref-bandx/2;
                x2 = xref+bandx/2;
                xfilt = ofilter(x1, x2, sz);

            else

                % Two X bands centred at 0 and 90 degrees.
                % Each has total bandwidth bandx.

                halfx = bandx/2;

                xfilt = ...
                    ofilter(180-halfx,180,sz) + ...
                    ofilter(0,halfx,sz) + ...
                    ofilter(90-halfx,90+halfx,sz);

                % Orthogonal diagnostic filters
                apfilt = ofilter(apref-bandab/2, ...
                                 apref+bandab/2, sz);

                bpfilt_orient = ofilter(bpref-bandab/2, ...
                                       bpref+bandab/2, sz);
            end

            %% Generate common X
            nzX = noise2d(sz,1,-1,1);
            bpX = bpimage(nzX,bpfilt);
            x   = bpimage(bpX,xfilt);

            x = x-mean(x(:));
            x = x/sqrt(mean(x(:).^2));

            imwrite(Scale(x),fullfile(stimDir,'x.jpg'),'jpg');

            %% Generate textures
            for i = 1:n

                nz = noise2d(sz,1,-1,1);
                bpnoise = bpimage(nz,bpfilt);

                % A and B
                a = bpimage(bpnoise,afilt);
                b = bpimage(bpnoise,bfilt);

                a = a-mean(a(:));
                a = a/sqrt(mean(a(:).^2));

                b = b-mean(b(:));
                b = b/sqrt(mean(b(:).^2));

                % Save diagnostic components
                imwrite(Scale(a),fullfile(stimDir, ...
                    sprintf('eA_%d.jpg',i)),'jpg');

                imwrite(Scale(b),fullfile(stimDir, ...
                    sprintf('eB_%d.jpg',i)),'jpg');

                % Save trained composites
                imwrite(Scale(abmult*a+xmult*x),fullfile(stimDir, ...
                    sprintf('cAX_%d.jpg',i)),'jpg');

                imwrite(Scale(abmult*b+xmult*x),fullfile(stimDir, ...
                    sprintf('cBX_%d.jpg',i)),'jpg');

                %% E2 orthogonal transfer
                if strcmp(experiment,'E2')

                    ap = bpimage(bpnoise,apfilt);
                    bp = bpimage(bpnoise,bpfilt_orient);

                    ap = ap-mean(ap(:));
                    ap = ap/sqrt(mean(ap(:).^2));

                    bp = bp-mean(bp(:));
                    bp = bp/sqrt(mean(bp(:).^2));

                    imwrite(Scale(ap),fullfile(stimDir, ...
                        sprintf('eAp_%d.jpg',i)),'jpg');

                    imwrite(Scale(bp),fullfile(stimDir, ...
                        sprintf('eBp_%d.jpg',i)),'jpg');

                    imwrite(Scale(abmult*ap+xmult*x),fullfile(stimDir, ...
                        sprintf('cpAX_%d.jpg',i)),'jpg');

                    imwrite(Scale(abmult*bp+xmult*x),fullfile(stimDir, ...
                        sprintf('cpBX_%d.jpg',i)),'jpg');
                end
            end

            disp(['Saved ',experiment,' condition s',num2str(cond), ...
                ': ref=',num2str(ref), ...
                ': a =',num2str(aref), ...
                ': b =',num2str(bref), ...
                ', band=',num2str(bandab), ...
                ', f2=',num2str(f2)]);

            cond = cond+1;
        end
    end
end




% % E2
% refs   = 45; %[20, 30];       % reference orientations (deg)
% sep = 10;
% bands  = 8; % [10, 30];       % orientation bandwidths (deg)
% sfHigh = 8; %[4, 8];         % high spatial frequency cutoff
% sfLow  = 2;              % low spatial frequency cutoff
%
% n      = 5;              % number of samples per condition
% sz     = 256;            % image size
% xref   = 90;             % X orientation
% bandx  = 60;             % X band
% xmult = 1;
%
%
% % E1
% % Design factors
% % refs   = 30; %[20, 30];       % reference orientations (deg)
% % bands  = 30; % [10, 30];       % orientation bandwidths (deg)
% % sfHigh = 4; %[4, 8];         % high spatial frequency cutoff
% % sfLow  = 2;              % low spatial frequency cutoff
% %
% % n      = 30;              % number of samples per condition
% % sz     = 256;            % image size
% % xref   = 90;             % X orientation
% % bandx  = 80;             % X band
% % xmult = 1;
%
% % Seed for reproducibility
% seed = randi(1e6);
% disp(['Seed used: ', num2str(seed)]);
% rng(seed);
%
% % Counter for folder names s1–s8
% cond = 1;
%
% % Loop over all 2x2x2 conditions
% for rIdx = 1:length(refs)
%     for bandIdx = 1:length(bands)
%         for fIdx = 1:length(sfHigh)
%
%             ref    = refs(rIdx);
%             bandab = bands(bandIdx);
%             f2     = sfHigh(fIdx);
%
%             % Folder for this condition
%             folderName = sprintf('s%d_ref%d_band%d_f2_%d_xband%d', cond, ref, bandab, sfHigh(fIdx), bandx);
%             folderName2 = sprintf('s%d', cond);
%             stimDir = fullfile(baseStimDir, folderName);
%             stimDir2 = fullfile(baseStimDir, folderName2);
%
%            % stimDir = fullfile(baseStimDir, sprintf('s%d', cond));
%             if ~exist(stimDir, 'dir')
%                 mkdir(stimDir);
%             end
%
%             % % Reference orientation and band
%             aref   = ref-sep/2;
%             bref  = ref+sep/2;
%
%             % E1
%             % aref   = ref;
%             % bref   = 180-ref;
%
%             % Orientation ranges
%             a1 = aref - bandab/2; a2 = aref + bandab/2;
%             b1 = bref - bandab/2; b2 = bref + bandab/2;
%             x1 = xref - bandx/2;  x2 = xref + bandx/2;
%
%             % Define filters
%             bpfilt = bpfilter(sfLow, sfHigh(fIdx), sz); % bandpass filter
%             afilt  = ofilter(a1, a2, sz);
%             bfilt  = ofilter(b1, b2, sz);
%             xfilt  = ofilter(x1, x2, sz);
%
%             % Pre-allocate arrays
%             nz      = zeros(sz, sz, n);
%             bpnoise = zeros(sz, sz, n);
%             aMat       = zeros(sz, sz, n);
%             bMat    = zeros(sz, sz, n);  % renamed from 'b' to avoid conflict
%            % x       = zeros(sz, sz, n);
%
%             % --- Generate X once per condition ---
%             nzX = noise2d(sz, 1, -1, 1);        % Gaussian noise for X
%             bpX = bpimage(nzX, bpfilt);          % bandpass filtered
%             x = bpimage(bpX, xfilt);             % orientation filtered X
%             x = x / sqrt(mean(x(:).^2));         % normalize energy
%             imwrite(Scale(x), fullfile(stimDir, 'x.jpg'), 'jpg');
%
%             % Generate textures
%             for i = 1:n
%                 nz(:,:, i)      = noise2d(sz, 1, -1, 1);           % Gaussian noise
%                 bpnoise(:,:, i) = bpimage(nz(:,:, i), bpfilt);     % bandpass filtered
%
%                 aMat(:,:, i)    = bpimage(bpnoise(:,:, i), afilt);    % A filtered
%                 aMat(:,:, i) = aMat(:,:, i) - mean(aMat(:,:, i), 'all');
%                 aMat(:,:, i) = aMat(:,:, i) / sqrt(mean(aMat(:,:, i).^2, 'all'));
%                 bMat(:,:, i) = bpimage(bpnoise(:,:, i), bfilt);    % B filtered
%                 bMat(:,:, i) = bMat(:,:, i) - mean(bMat(:,:, i), 'all');
%                 bMat(:,:, i) = bMat(:,:, i) / sqrt(mean(bMat(:,:, i).^2, 'all'));
%                % x(:,:, i)    = bpimage(bpnoise(:,:, i), xfilt);    % X filtered
%
%
%                 % Fa = abs(fftshift(fft2(aMat(:,:,i)))).^2;
%                 % Fb = abs(fftshift(fft2(bMat(:,:,i)))).^2;
%                 %
%                 % % remove DC
%                 % ctr = floor(sz/2) + 1;
%                 % Fa(ctr,ctr) = 0;
%                 % Fb(ctr,ctr) = 0;
%                 %
%                 % % frequency grid
%                 % [xg,yg] = meshgrid(-sz/2:sz/2-1, -sz/2:sz/2-1);
%                 % theta = atan2(yg,xg);
%                 %
%                 % % axial orientation concentration
%                 % coherence_a = abs(sum(Fa(:).*exp(1i*2*theta(:)))) / sum(Fa(:))
%                 % coherence_b = abs(sum(Fb(:).*exp(1i*2*theta(:)))) / sum(Fb(:))
%
%                 % Save AX/BX images
%                 imwrite(Scale(aMat(:,:,i)), fullfile(stimDir, sprintf('eA_%d.jpg', i)), 'jpg');
%                 imwrite(Scale(bMat(:,:,i)), fullfile(stimDir, sprintf('eB_%d.jpg', i)), 'jpg');
%                 imwrite(Scale(aMat(:,:,i)+xmult*x), fullfile(stimDir, sprintf('cAX_%d.jpg', i)), 'jpg');
%                 imwrite(Scale(bMat(:,:,i)+xmult*x), fullfile(stimDir, sprintf('cBX_%d.jpg', i)), 'jpg');
%                 % imwrite(Scale(aMat(:,:,i)+xmult*x), fullfile(stimDir2, sprintf('AX_%d.jpg', i)), 'jpg');
%                 % imwrite(Scale(bMat(:,:,i)+xmult*x), fullfile(stimDir2, sprintf('BX_%d.jpg', i)), 'jpg');
%             end
%
%             disp(['Saved condition s', num2str(cond), ...
%                   ': ref=', num2str(ref), ', band=', num2str(bandab), ', f2=', num2str(sfHigh(fIdx))]);
%
%             cond = cond + 1; % next condition
%         end
%     end
% end
