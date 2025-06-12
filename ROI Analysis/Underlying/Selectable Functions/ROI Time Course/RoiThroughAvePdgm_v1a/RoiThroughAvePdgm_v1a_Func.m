%=========================================================
% 
%=========================================================

function [FIT,err] = RoiThroughAvePdgm_v1a_Func(FIT,INPUT)

Status2('busy','Roi Through Averages',2);
Status2('done','',3);

err.flag = 0;
err.msg = '';

%---------------------------------------------
% Get Input
%---------------------------------------------
ROI = INPUT.ROI;
if isfield(INPUT,'IMAGEANLZ')
    sz = IMAGEANLZ.GetBaseImageSize([]);
    Len = sz(6);
    if Len == 1
        err.flag = 1;
        err.msg = 'Not arrayed image';
        return
    end
    for n = 1:Len
        IMAGEANLZ.SetDim6(n);
        ROI_AbsAve(n) = mean(abs(ROI.GetComplexROIDataArray(IMAGEANLZ)));
%         ROI_CplxAve(n) = mean(ROI.GetComplexROIDataArray(IMAGEANLZ));
%         ROI_AbsCplxAve(n) = abs(mean(ROI.GetComplexROIDataArray(IMAGEANLZ)));
    end
else
    sz = size(INPUT.IMG.Im);
    Len = sz(6);
    if Len == 1
        err.flag = 1;
        err.msg = 'Not arrayed image';
        return
    end
    for n = 1:Len
        Im = squeeze(INPUT.IMG.Im(:,:,:,:,:,n));
%        RoiVals(n) = mean(abs(Im(logical(ROI.roimask))));
%        RoiVals(n) = mean(Im(logical(ROI.roimask)));
%        RoiVals(n) = abs(mean(Im(logical(ROI.roimask))));
        RoiVals(n) = mean(Im(logical(ROI.roimask)));
    end
end
rRoiVals = RoiVals/mean(RoiVals);

smrRoiVals = smooth([rRoiVals rRoiVals rRoiVals],11);
SNR = mean(RoiVals)/std(RoiVals)

%---------------------------------------------
% Plot
%---------------------------------------------
figure(12341235); hold on;

plot(rRoiVals);
plot(smrRoiVals(53:104),'k');


%[h,p,ci,stats] = ttest(rRoiVals(1:25),rRoiVals(26:50))  
%[h,p,ci,stats] = ttest(rRoiVals(1:26),rRoiVals(27:52))  
[h,p,ci,stats] = ttest2(rRoiVals(10:36),[rRoiVals(36:52) rRoiVals(1:9)])  

figure(2345);
plot(rRoiVals(27:52) - rRoiVals(1:26))

% [h,p] = ttest2(RoiVals(1:25),RoiVals(26:50))    
% Pdm0 = [-1*ones(1,25) 1*ones(1,25)];
% [rho0,pval0] = corr(RoiVals.',Pdm0.')


FIT.ExpDisp = '';
FIT.saveable = 'no';
FIT.label = '';

Status2('done','',2);
Status2('done','',3);
