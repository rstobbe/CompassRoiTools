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

%---------------------------------------------
% Plot
%---------------------------------------------
hFig = figure(INPUT.figure);
histogram(RoiArr);
hAx = gca;

xlabel('SignalValue','fontsize',10,'fontweight','bold');
ylabel('Voxels','fontsize',10,'fontweight','bold');
% hFig.Units = 'inches';
% hFig.Position = [5 5 2.8 2.3];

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
