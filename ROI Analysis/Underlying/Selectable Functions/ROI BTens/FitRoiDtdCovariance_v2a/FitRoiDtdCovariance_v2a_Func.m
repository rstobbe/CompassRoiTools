%=========================================================
% 
%=========================================================

function [CALC,err] = FitRoiDtdCovariance_v1a_Func(CALC,INPUT)

Status2('busy','Fit Roi Dtd-Covariance',2);
Status2('done','',3);

err.flag = 0;
err.msg = '';

%---------------------------------------------
% Get Input
%---------------------------------------------
ROI = INPUT.ROI;
if isfield(INPUT,'IMAGEANLZ')
    IMAGEANLZ = INPUT.IMAGEANLZ;
    sz = IMAGEANLZ.GetBaseImageSize([]);
    if sz(4) == 1
        err.flag = 1;
        err.msg = 'Not arrayed diffusion image';
        return
    end
    for n = 1:sz(4)
        IMAGEANLZ.SetDim4(n);
        S(n,1) = mean(ROI.GetROIDataArray(IMAGEANLZ));
    end
    ImageName = GetImageName(IMAGEANLZ);
    ImagePath = GetImagePath(IMAGEANLZ);
else
    sz = size(INPUT.IMG.Im);
    if length(sz) == 3 
        err.flag = 1;
        err.msg = 'Not arrayed diffusion image';
        return
    end
    if sz(4) == 1
        err.flag = 1;
        err.msg = 'Not arrayed diffusion image';
        return
    end
    for n = 1:sz(4)
        Im = INPUT.IMG.Im(:,:,:,n);
        S(n,1) = gather(mean(Im(logical(ROI.roimask))));
    end
    ImageName = INPUT.IMG.name;
    ImagePath = INPUT.IMG.path;
end

hFig = figure(INPUT.figure);
hAx = gca;
%hAx.YScale = 'log';
hold(hAx,'on');

%---------------------------------------------
% Load xps
%---------------------------------------------
[~,Name,~] = fileparts(ImageName);
out = load([ImagePath,Name,'_xps.mat']);
xps = out.xps;

%---------------------------------------------
% Swedish Stuff
%---------------------------------------------
opt = dtd_covariance_opt;
opt = mplot_opt(opt);
opt = mdm_opt(opt);
opt.dtd_covariance.do_regularization = 0;
opt.dtd_covariance.do_heteroscedasticity_correction = 1;
opt.dtd_covariance.allow_subspace_estimation = 1;
opt.dtd_covariance.do_clamping = 0;

% inds = round(xps.b_delta*1000)/1000 == 1;
% xps = mdm_xps_subsample(xps,inds);
% S = S(inds);

% fit and produce fitted signal + display parameters
[m,~,n_rank] = dtd_covariance_1d_data2fit(S,xps,opt);
S_fit = dtd_covariance_1d_fit2data(m, xps);
dps = dtd_covariance_1d_fit2param(m, [], opt)

% plot with powder average, but also visualize the directions
xps_pa = mdm_xps_pa(msf_rmfield(xps, 'c_volume'));

% avoid some strange misrepresentations
opt.mio.pa.method = 'ari'; 
S_pa = squeeze(mio_pa(permute(cat(2, S, S_fit), [2 3 4 1]), xps, opt));

% find unique b_deltas
b_delta_input = round(xps_pa.b_delta(xps_pa.b > 0) * 100) / 100;
[b_delta_uni,~] = unique(b_delta_input);
b_delta_uni = sort(b_delta_uni);

%------
% ConstScale = 2678;
% Rat = dps.s0/ConstScale;
% dps.s0 = ConstScale;
%------
Rat = 1;
%------

% Plot data for different b_deltas
for c = 1:numel(b_delta_uni)
    
    % plot data points
    ind = abs(xps_pa.b_delta - b_delta_uni(c)) < opt.mdm.pa.db_delta2;
    b = xps_pa.b(ind);
    col = mplot_b_shape_to_col(b_delta_uni(c));
    plot(hAx, b * 1e-9, S_pa(1,ind) / dps.s0, 'o', ...
        'markersize', 2, 'color', col, ...
        'markerfacecolor', col); 

    % plot curve from fit
    doline = 1;
    if doline == 1
        b_pa = linspace(0, max(xps.b) * 1.05, 30);
        signal_pa = zeros(size(b_pa));
        for c_b = 1:numel(b_pa)
            bt_tmp = tm_tpars_to_1x6(b_pa(c_b), b_delta_uni(c), uvec_tricosa);
            xps_tmp = mdm_xps_from_bt(bt_tmp);
            signal_pa(c_b) = mean(dtd_covariance_1d_fit2data(m, xps_tmp));
        end
        hFit(c) = plot(hAx, b_pa * 1e-9, signal_pa / dps.s0, '-', 'linewidth', 0.5, 'color', col);
    end

    % plot the actual datapoints
    dodatapoints = 0;
    if dodatapoints == 1
        for c_b = 1:numel(b)
            ind2 = abs(xps.b_delta - b_delta_uni(c)) < opt.mdm.pa.db_delta2;
            ind2 = ind2 & abs(xps.b - b(c_b)) < opt.mdm.pa.db;
            p = linspace(-1, 1, sum(ind2))';
            p = p / 10;
            [~,ind3] = sort(S_fit(ind2));
            sf = @(x) x(ind3);
            plot(hAx, (b(c_b) * 1e-9 + p), sf(S(ind2)) / dps.s0, 'k.', 'color', col);
            plot(hAx, (b(c_b) * 1e-9 + p), sf(S_fit(ind2)) / dps.s0, 'k-', 'color', col);
        end
    end
end
   
% plot MD line
if doline == 1
    hFit(c+1) = plot(hAx, b_pa * 1e-9, Rat*exp(-b_pa * 1e-9 * dps.MD), '-', 'linewidth', 0.5, 'color', 'r');
end
    
%---------------------------------------------
% Beautify
%---------------------------------------------
xlim([0 2.1]);
%ylim([0.1 1.00]);
ylim([0.2 1.05]);
xlabel('b [ms/um^2]', 'fontsize', 11);
ylabel('Relative Signal', 'fontsize', 11);

% l_str = cell(1,numel(b_delta_uni));
% for c = 1:numel(b_delta_uni)
%     l_str{c} = ['b_\Delta = ' num2str(b_delta_uni(c))];
% end
% l_str{c+1} = 'MD From Fit';
% legend(hFit,l_str, 'location', 'southwest');
% legend('boxoff');

% title(hAx, sprintf([...
%     'MD = %1.2f, FA = %1.2f, uFA = %1.2f\n' ...
%     'MK_I = %1.2f, MK_A = %1.2f\n' ...
%     'MEAS RANK = %i, REG FIT = %i'], ...
%     dps.MD, dps.FA, dps.uFA, ...
%     dps.MKi, dps.MKa, ...
%     n_rank, opt.dtd_covariance.do_regularization));

hFig.Units = 'inches';
%hFig.Position = [8 6 2.5 2.2];
hFig.Position = [8 6 3.5 2.5];
hAx.XMinorTick = 'off';
hAx.YMinorTick = 'off';
box on;

%---------------------------------------------
% Return for Save
%---------------------------------------------
hFig.Name = [INPUT.ImageName,'  ',INPUT.RoiName];
hFig.NumberTitle = 'off';

fig = 1;
CALC.Figure(fig).Name = ['DtdCov_',INPUT.ImageName,'_',INPUT.RoiName];
CALC.Figure(fig).Type = 'Graph';
CALC.Figure(fig).hFig = hFig;
CALC.Figure(fig).hAx = hAx;

CALC.name = 'DtdCov';
CALC.saveable = 1;
CALC.label = '';

Panel(1,:) = {'','','Output'};
Panel(2,:) = {'',CALC.method,'Output'};
CALC.Panel = Panel;

Status2('done','',2);
Status2('done','',3);
