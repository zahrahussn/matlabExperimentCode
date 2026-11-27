%% AX/BX diagonal-orientation pilot
% Requires existing functions: noise2d, bpfilter, bpimage, ofilter, Scale.
% A, B, and X use independent noise realisations. X is fixed within a set.
clearvars;

baseStimDir = fullfile(pwd, 'stimuli_diagonal_pilot');
if ~exist(baseStimDir,'dir'), mkdir(baseStimDir); end

% Pilot grid: A and B straddle 45 degrees by +/- half the separation.
reference = 45;
separations = [10];  % total A-to-B angular separation (degrees; 10 20 30)
bands = [4 8];  % [4 8]          % full orientation passband width (degrees)
xref = [135] ;
bandx = 20;
sfLow = 2;
sfHigh = 4;             % increase from 4 for more orientation structure
xmults = [0.5]; % [0.5 1]        % X-to-diagnostic RMS ratio
n = 2;
sz = 256;
seed = 123456;
rng(seed);

% Independent A/B/X Gaussian noise. No image is reused across sets.
% Same X exemplar is shared across all AX/BX stimuli within a set.
cond = 0;
for sep = separations
    for bandab = bands
        for xmult = xmults
            cond = cond + 1;
            aref = reference - sep/2;
            bref = reference + sep/2;
            aRange = [aref-bandab/2, aref+bandab/2];
            bRange = [bref-bandab/2, bref+bandab/2];
            xRange = [xref-bandx/2, xref+bandx/2];
            % The passbands should be disjoint for the pilot.
            assert(aRange(2) < bRange(1), 'A and B passbands overlap.');
            assert(bRange(2) < xRange(1), 'B and X passbands overlap.');

            stimDir = fullfile(baseStimDir, sprintf('s%02d_sep%d_band%d_xref%d_xmult%g',cond,sep,bandab,xref,xmult));
            if ~exist(stimDir,'dir'), mkdir(stimDir); end
            bp = bpfilter(sfLow,sfHigh,sz);
            af = ofilter(aRange(1),aRange(2),sz);
            bf = ofilter(bRange(1),bRange(2),sz);
            xf = ofilter(xRange(1),xRange(2),sz);

            x = bpimage(bpimage(noise2d(sz,1,-1,1),bp),xf);
            x = x-mean(x(:));
            x = x/sqrt(mean(x(:).^2));
            imwrite(Scale(x),fullfile(stimDir,'X.png'));

            for i = 1:n
                % Separate draws, including for A versus B.
                a = bpimage(bpimage(noise2d(sz,1,-1,1),bp),af);
                b = bpimage(bpimage(noise2d(sz,1,-1,1),bp),bf);
                a = a-mean(a(:)); a = a/sqrt(mean(a(:).^2));
                b = b-mean(b(:)); b = b/sqrt(mean(b(:).^2));
                ax = a+xmult*x;
                bx = b+xmult*x;

                % Shared linear mapping for AX/BX; do NOT Scale each compound
                % independently, which can alter relative contrast across exemplars.
                % 4 RMS of the expected compound is mapped to +/- 0.45;
                % rare extreme values are clipped symmetrically.
                gain = 0.45/(4*sqrt(1+xmult^2));
                axImg = min(max(0.5+gain*ax,0),1);
                bxImg = min(max(0.5+gain*bx,0),1);
                imwrite(uint8(round(255*axImg)),fullfile(stimDir,sprintf('AX_%03d.png',i)));
                imwrite(uint8(round(255*bxImg)),fullfile(stimDir,sprintf('BX_%03d.png',i)));
                if i == 1
                    % Diagnostics are shown separately, not rescaled compounds.
                    imwrite(Scale(a),fullfile(stimDir,'A_example.png'));
                    imwrite(Scale(b),fullfile(stimDir,'B_example.png'));
                end
            end
            fprintf('s%02d: A=%g, B=%g, X=%g; band=%g, Xmult=%g\n', ...
                cond,aref,bref,xref,bandab,xmult);
        end
    end
end
fprintf('Saved %d pilot conditions to %s\n',cond,baseStimDir);
