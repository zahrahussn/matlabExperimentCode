%% Oriented texture generation for 2x2x2 design (AX/BX)
clear all
Scale = @(x) (x-min(x(:)))./(max(x(:))-min(x(:)));

% Base stimulus folder
baseStimDir = '/Users/zhussain1/Dropbox/Research/Ongoing/preexposureLearning/code/stimuli/E1_PSYC605/';

%% Experiment selection
experiment = 'E1';   % 'E1' or 'E2'

switch experiment

    case 'E1'
        refs   = 30;
        sep    = 10;       % not used in E1
        bands  = 30;
        sfHigh = 4;
        sfLow  = 2;

        n      = 60;
        sz     = 256;
        xref   = 90;
        bandx  = 80;
        abmult = 0.65;        % original E1 equal component weighting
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
seed=12;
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

           if strcmp(experiment,'E1')
    folderName = sprintf('%s_s%d_ref%d_sep%d_band%d_f2_%d_abmult%.2f_xmult%.2f', ...
        experiment, cond, ref, thisSep, bandab, f2, abmult, xmult);

          elseif strcmp(experiment,'E2')
              folderName = sprintf('%s_s%d_ref%d_sep%d_band%d_f2_%d_xbandflank%d_abmult%.2f_xmult%.2f', ...
                  experiment, cond, ref, thisSep, bandab, f2, 2*bandx, abmult, xmult);
          end

            stimDir = fullfile(baseStimDir, sprintf('%s_symX_seed%d', folderName, seed));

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

            % Symmetrise Fourier power, preserving random phases.
            F = fft2(x);
            P = abs(F).^2;
            idx = [1, sz:-1:2]; % negative frequency indices

            % Reflection symmetry about the horizontal/vertical axes
            Psym = (P + P(:,idx) + P(idx,:) + P(idx,idx))/4;

            if strcmp(experiment,'E2')
                % Also enforce 90-degree rotational symmetry
                Psym = (Psym + Psym.')/2;
            end

            Psym(1,1) = 0;
            Fsym = sqrt(Psym).*exp(1i*angle(F));
            x = real(ifft2(Fsym));

            % Check symmetry before image scaling and JPEG export
            Pcheck = abs(fft2(x)).^2;
            symError = norm(Pcheck-Pcheck(:,idx),'fro') / norm(Pcheck,'fro');
            fprintf('X reflection symmetry error: %.3g\n',symError);
            if strcmp(experiment,'E2')
                rotError = norm(Pcheck-Pcheck.','fro') / norm(Pcheck,'fro');
                fprintf('X rotation symmetry error: %.3g\n',rotError);
            end

            x = x-mean(x(:));
            x = x/sqrt(mean(x(:).^2));

            imwrite(Scale(x),fullfile(stimDir,sprintf('x_%d.jpg',seed)),'jpg');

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


               if strcmp(experiment,'E1')
               % Save trained composites
                imwrite(Scale(abmult*a+xmult*x),fullfile(stimDir, ...
                    sprintf('AX_%d.jpg',i)),'jpg');

                imwrite(Scale(abmult*b+xmult*x),fullfile(stimDir, ...
                    sprintf('BX_%d.jpg',i)),'jpg');

                %% E2 orthogonal transfer
                elseif strcmp(experiment,'E2')

                    ap = bpimage(bpnoise,apfilt);
                    bp = bpimage(bpnoise,bpfilt_orient);

                    ap = ap-mean(ap(:));
                    ap = ap/sqrt(mean(ap(:).^2));

                    bp = bp-mean(bp(:));
                    bp = bp/sqrt(mean(bp(:).^2));

                     % Save trained composites
                    imwrite(Scale(abmult*a+xmult*x),fullfile(stimDir, ...
                        sprintf('cAX_%d.jpg',i)),'jpg');

                    imwrite(Scale(abmult*b+xmult*x),fullfile(stimDir, ...
                        sprintf('cBX_%d.jpg',i)),'jpg');

                      % Save transfer composites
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



