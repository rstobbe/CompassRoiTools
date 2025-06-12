%=========================================================
% 
%=========================================================

function [FIT,err] = FitDistTool_v1b_Func(FIT,INPUT)

Status2('busy','Fit Distribution',2);
Status2('done','',3);

err.flag = 0;
err.msg = '';

%---------------------------------------------
% Get Input
%---------------------------------------------
ROI = INPUT.ROI;
if isfield(INPUT,'IMAGEANLZ')
    RoiArr = ROI.GetROIDataArray(INPUT.IMAGEANLZ);
else
    RoiArr = INPUT.IMG.Im(logical(ROI.roimask));
end
clear INPUT

%---------------------------------------------
% Remove Zeros
%---------------------------------------------
RoiArr2 = [];
for i = 1:length(RoiArr)
    if RoiArr(i) ~= 0
        RoiArr2 = [RoiArr2 RoiArr(i)];       % want to estimate a Rician distribution which can't handle zeros.
    end
end
length(RoiArr2);

%---------------------------------------------
% Fit ROI (absolute value)
%---------------------------------------------
dfittool(abs(RoiArr2));

FIT.Panel = [];

FIT.ExpDisp = '';
FIT.saveable = 'no';
FIT.label = '';
FIT.name = 'FitDistTool';

Status2('done','',2);
Status2('done','',3);
