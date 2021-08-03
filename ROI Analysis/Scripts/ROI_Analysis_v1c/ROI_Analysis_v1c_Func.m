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
    else
        INPUT.IMG = IMLOAD.IMG{p};
        [~,ImageName,~] = fileparts(IMLOAD.IMG{p}.name);
        ImagePath = IMLOAD.IMG{p}.path;
    end
    INPUT.ImageName = ImageName;
    for n = 1:length(ROIS)
        INPUT.ROI = ROIS(n);
        INPUT.RoiName = ROIS(n).roiname;
        INPUT.figure = 10000 + (p-1)*100 + (n-1);
        [CALC,err] = func(CALC,INPUT);
        if err.flag
            return
        end
        for m = 1:length(CALC.label)
            ROIANLZ.(CALC.label{m})(n) = CALC.return(m);
        end
        ROIANLZ.Panel = [ROIANLZ.Panel;CALC.Panel];
        if isfield(CALC,'Figure')
            ROIANLZ.Figure(n) = CALC.Figure;
        end
        RoiNames{n} = ROIS(n).roiname;
    end
    clear INPUT;
    if ~isempty(CALC.label) && logical(saveable) && logical(CALC.saveable)
        if m == 1
            T = table(ROIANLZ.(CALC.label{1}).','RowNames',RoiNames)
        elseif m == 2
            T = table(ROIANLZ.(CALC.label{1}).',ROIANLZ.(CALC.label{2}).','RowNames',RoiNames)
        elseif m == 3
            T = table(ROIANLZ.(CALC.label{1}).',ROIANLZ.(CALC.label{2}).',ROIANLZ.(CALC.label{3}).','RowNames',RoiNames,'VariableNames',{CALC.label{1},CALC.label{2},CALC.label{3}})
        end
        writetable(T,[ImagePath,CALC.Name,'_',ImageName,'.xlsx'],'WriteRowNames',true);
    end
end

ROIANLZ.saveable = logical(saveable) && logical(CALC.saveable);
ROIANLZ.name = CALC.name;
ROIANLZ.PanelOutput = cell2struct(ROIANLZ.Panel,{'label','value','type'},2);   

Status2('done','',1);
Status2('done','',2);
Status2('done','',3);
