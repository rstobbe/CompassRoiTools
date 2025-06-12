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
    sz = size(INPUT.IMG.Im);
    for n = 1:sz(4)
        Im0 = INPUT.IMG.Im(:,:,:,n);
        RoiArr(n) = angle(mean(Im0(logical(ROI.roimask))));
    end
end
clear INPUT

%---------------------------------------------
% Fit ROI (absolute value)
%---------------------------------------------
figure(345634); hold on;
plot(RoiArr);




FIT.Panel = [];

FIT.ExpDisp = '';
FIT.saveable = 'no';
FIT.label = '';
FIT.name = 'FitDistTool';

Status2('done','',2);
Status2('done','',3);
