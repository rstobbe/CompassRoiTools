%=========================================================
% 
%=========================================================

function [ROIANLZ,err] = ROI_Analysis_v1d_Func(ROIANLZ,INPUT)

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

%---------------------------------------------
% Calculate ROI Parameters
%---------------------------------------------
func = str2func([ROIANLZ.analysisfunc,'_Func']);  
ROIANLZ.Panel(1,:) = {'','','Output'};
ROIANLZ.Panel(2,:) = {'',ROIANLZ.method,'Output'};

INPUT.IMLOAD = IMLOAD;
INPUT.ROIS = ROIS;
[CALC,err] = func(CALC,INPUT);
if err.flag
    return
end

ROIANLZ.saveable = CALC.saveable;
ROIANLZ.name = CALC.name;
ROIANLZ.PanelOutput = cell2struct(ROIANLZ.Panel,{'label','value','type'},2);   

Status2('done','',1);
Status2('done','',2);
Status2('done','',3);
