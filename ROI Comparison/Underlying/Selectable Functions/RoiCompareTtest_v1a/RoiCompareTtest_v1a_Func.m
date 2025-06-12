%=========================================================
% 
%=========================================================

function [FIT,err] = RoiCompareTtest_v1a_Func(FIT,INPUT)

Status2('busy','Fit Distribution',2);
Status2('done','',3);

err.flag = 0;
err.msg = '';

%---------------------------------------------
% Get Input
%---------------------------------------------
ROIS = INPUT.ROIS;
if isfield(INPUT,'IMAGEANLZ')
    for n = 1:length(ROIS)
        RoiArr{n} = ROIS(n).GetROIDataArray(INPUT.IMAGEANLZ);
    end
else
    for n = 1:length(ROIS)
        RoiArr{n} = INPUT.IMG.Im(logical(ROIS(n).roimask));
    end
end
clear INPUT

Roi2 = real(RoiArr{2})
inds = Roi2 < 0.28677;
PropNeg = sum(inds)/length(Roi2)

%---------------------------------------------
% Ttest
%---------------------------------------------
MeanRoi1 = mean(real(RoiArr{1}))
MeanRoi2 = mean(real(RoiArr{2}))
[h,p,ci,stats] = ttest2(real(RoiArr{1}),real(RoiArr{2}),'Vartype','unequal')

FIT.ExpDisp = '';
FIT.saveable = 'yes';
FIT.label = '';
FIT.name = 'FitDistTool';

Status2('done','',2);
Status2('done','',3);
