%=========================================================
% 
%=========================================================

function [PLTDIST,err] = PlotRoiDistribution_v1b_Func(PLTDIST,INPUT)

Status2('busy','Plot Distribution',2);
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

Std = std(RoiArr)

%---------------------------------------------
% Tests
%---------------------------------------------
% Rat10 = sum(abs(RoiArr)<10)/length(RoiArr)
Rat20 = sum(abs(RoiArr)<20)/length(RoiArr)
Rat40 = sum(abs(RoiArr)<40)/length(RoiArr)
% Rat25 = sum(abs(RoiArr)<25)/length(RoiArr)
% Rat50 = sum(abs(RoiArr)<50)/length(RoiArr)

%---------------------------------------------
% Plot
%---------------------------------------------
hFig = figure(INPUT.figure);
histogram(RoiArr,(-50:5:50)+2.5);
hAx = gca;
xlim([-50 50]);

xlabel('SignalValue','fontsize',10,'fontweight','bold');
ylabel('Voxels','fontsize',10,'fontweight','bold');
hFig.Units = 'inches';
hFig.Position = [5 5 2.8 2.3];

hFig.Name = [INPUT.ImageName,'  ',INPUT.RoiName];
hFig.NumberTitle = 'off';

fig = 1;
PLTDIST.Figure(fig).Name = ['RoiDist_',INPUT.ImageName,'_',INPUT.RoiName];
PLTDIST.Figure(fig).Type = 'Graph';
PLTDIST.Figure(fig).hFig = hFig;
PLTDIST.Figure(fig).hAx = hAx;

PLTDIST.name = 'RoiDistribution';
PLTDIST.saveable = 1;
PLTDIST.label = '';

Panel(1,:) = {'','','Output'};
Panel(2,:) = {'',PLTDIST.method,'Output'};
PLTDIST.Panel = Panel;

Status2('done','',2);
Status2('done','',3);
