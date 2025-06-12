%=========================================================
% 
%=========================================================

function [ROIANLZ,err] = ROI_Analysis_v1c_Func(ROIANLZ,INPUT)

Status('busy','ROI Analysis');
Status2('done','',2);
Status2('done','',3);

err.flag = 0;
err.msg = '';

%---------------------------------------------
% Get Input
%---------------------------------------------
CALC = INPUT.CALC;
LOAD = INPUT.LOAD;
IMLOAD = INPUT.IMLOAD;
clear INPUT
saveable = 1;

%---------------------------------------------
% Load ROI
%---------------------------------------------
func = str2func([ROIANLZ.loadfunc,'_Func']);
INPUT = struct();
[LOAD,err] = func(LOAD,INPUT);
if err.flag
    return
end
ROIS = LOAD.ROI;
if isempty(ROIS(1).savepath)
    saveable = 0;
end

%---------------------------------------------
% Load Image
%---------------------------------------------
func = str2func([ROIANLZ.imloadfunc,'_Func']);
INPUT = struct();
[IMLOAD,err] = func(IMLOAD,INPUT);
if err.flag
    return
end
if isfield(IMLOAD,'IMAGEANLZ')
    NumImages = length(IMLOAD.totgblnums);
    ImType = 1;
    saveable = 0;
else
    NumImages = length(IMLOAD.IMG);
    ImType = 2;
end

%---------------------------------------------
% Calculate ROI Parameters
%---------------------------------------------
func = str2func([ROIANLZ.analysisfunc,'_Func']);  
ROIANLZ.Panel(1,:) = {'','','Output'};
ROIANLZ.Panel(2,:) = {'',ROIANLZ.method,'Output'};
for p = 1:NumImages
    if ImType == 1
        IMAGEANLZ = IMLOAD.IMAGEANLZ;
        if NumImages > 1
            err = IMAGEANLZ.TestForImage(IMLOAD.totgblnums(p));
            if err.flag
                err.msg = 'Image error';
                return
            end
            IMAGEANLZ.AssignData(totgblnums);
        end
        INPUT.IMAGEANLZ = IMAGEANLZ;
        ImageName = GetImageName(IMAGEANLZ);
        ImagePath = GetImagePath(IMAGEANLZ);
    else
        INPUT.IMG = IMLOAD.IMG{p};
        [~,ImageName,~] = fileparts(IMLOAD.IMG{p}.name);
        ImagePath = IMLOAD.IMG{p}.path;
    end
    INPUT.ImageName = ImageName;

    INPUT.ROIS = ROIS;
    INPUT.figure = 10000 + (p-1);
    [CALC,err] = func(CALC,INPUT);
    if err.flag
        return
    end

    if isfield(CALC,'Figure')
        ROIANLZ.Figure = CALC.Figure;
    end

end

ROIANLZ.saveable = logical(saveable) && logical(CALC.saveable);
ROIANLZ.name = CALC.name;
ROIANLZ.PanelOutput = cell2struct(ROIANLZ.Panel,{'label','value','type'},2);   

Status2('done','',1);
Status2('done','',2);
Status2('done','',3);
