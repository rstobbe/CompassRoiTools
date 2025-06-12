%===========================================
% 
%===========================================

function [EDIT,err] = AndRois_v1a_Func(EDIT,INPUT)

Status2('busy','And Rois',2);
Status2('done','',3);

err.flag = 0;
err.msg = '';

%---------------------------------------------
% Get Input
%--------------------------------------------- 
ROIARR = INPUT.ROI;
clear INPUT;

%---------------------------------------------
% And Rois Masks
%---------------------------------------------
Mask = ROIARR(1).roimask;
for n = 2:length(ROIARR)
    Mask = Mask & ROIARR(n).roimask;
end
ROI = ROIARR(1);
ROI.ExternalDefineRoiMask('Axial',size(Mask),Mask);
ROI.SetInfo('AndRois');
EDIT.ROI = ROI;

EDIT.Suffix = 'And';

%---------------------------------------------
% Return
%---------------------------------------------
Status2('done','',2);
Status2('done','',3);

