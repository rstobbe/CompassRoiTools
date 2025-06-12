%=========================================================
% 
%=========================================================

function [EXPORT,err] = ExportRoiMeanImageArray_v1b_Func(EXPORT,INPUT)

Status2('busy','Export Roi Mean',2);
Status2('done','',3);

err.flag = 0;
err.msg = '';

IMLOAD = INPUT.IMLOAD;
ROIS = INPUT.ROIS;

if isfield(IMLOAD,'IMAGEANLZ')
    NumImages = length(IMLOAD.totgblnums);
    ImType = 1;
    saveable = 0;
    IMAGEANLZ = IMLOAD.IMAGEANLZ;
    ImageName = GetImageName(IMAGEANLZ);
    ImagePath = GetImagePath(IMAGEANLZ);
else
    NumImages = length(IMLOAD.IMG);
    ImType = 2;
    saveable = 1;
    IMG = IMLOAD.IMG{1};
    [~,ImageName,~] = fileparts(IMG.name);
    ImagePath = IMG.path;
end

if NumImages > 1
    err.flag = 1;
    err.msg = 'This function is built for one arrayed image';
    return
end

%---------------------------------------------
% Get Input
%---------------------------------------------
for n = 1:length(ROIS)
    ROI = ROIS(n);
    if isfield(INPUT.IMLOAD,'IMAGEANLZ')
        RoiMean(1,n) = mean(ROI.GetROIDataArray(INPUT.IMLOAD.IMAGEANLZ));
        ArrayNumber{1} = '1';
    else
        sz = size(IMG.Im);
        if(length(sz) == 3)
            sz(4) = 1;
        end
        for m = 1:sz(4)
            Im = IMG.Im(:,:,:,m);
            if strcmp(EXPORT.type,'Abs')
                RoiMean(m,n) = mean(abs(Im(logical(ROI.roimask))));
            elseif strcmp(EXPORT.type,'Real')
                RoiMean(m,n) = mean(real(Im(logical(ROI.roimask))));
            elseif strcmp(EXPORT.type,'Imag')
                RoiMean(m,n) = mean(imag(Im(logical(ROI.roimask))));
            end
            ArrayNumber{m} = num2str(m);
        end
    end
    RoiNames{n} = ROI.roiname;
end
% T = table(RoiMean.','VariableNames',RoiNames,'RowNames',ArrayNumber)
% T = table(RoiMean.','VariableNames',RoiNames)
T = table(RoiMean.')
%writetable(T,[ImagePath,ImageName,'_RoiAnlz.xlsx'],'WriteRowNames',true);

%---------------------------------------------
% Plot
%---------------------------------------------
EXPORT.name = 'RoiMean';
EXPORT.saveable = saveable;

Panel(1,:) = {'','','Output'};
Panel(2,:) = {'',EXPORT.method,'Output'};
EXPORT.Panel = Panel;

Status2('done','',2);
Status2('done','',3);
