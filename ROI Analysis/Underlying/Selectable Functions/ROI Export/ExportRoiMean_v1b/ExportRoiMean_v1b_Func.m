%=========================================================
% 
%=========================================================

function [EXPORT,err] = ExportRoiMean_v1b_Func(EXPORT,INPUT)

Status2('busy','Export Roi Mean',2);
Status2('done','',3);

err.flag = 0;
err.msg = '';

%---------------------------------------------
% Get Input
%---------------------------------------------
ROI = INPUT.ROI;
if isfield(INPUT,'IMAGEANLZ')
    RoiMean = mean(ROI.GetROIDataArray(INPUT.IMAGEANLZ));
else
    if strcmp(EXPORT.type,'Abs')
        RoiMean = mean(abs(INPUT.IMG.Im(logical(ROI.roimask))));
    elseif strcmp(EXPORT.type,'Real')
        RoiMean = mean(real(INPUT.IMG.Im(logical(ROI.roimask))));
    elseif strcmp(EXPORT.type,'Imag')
        RoiMean = mean(imag(INPUT.IMG.Im(logical(ROI.roimask))));
    end
end

%---------------------------------------------
% Plot
%---------------------------------------------
EXPORT.name = 'RoiMean';
EXPORT.saveable = 1;
EXPORT.label{1} = 'RoiMean';
EXPORT.return(1) = RoiMean;

Panel(1,:) = {'','','Output'};
Panel(2,:) = {'',EXPORT.method,'Output'};
EXPORT.Panel = Panel;

Status2('done','',2);
Status2('done','',3);
