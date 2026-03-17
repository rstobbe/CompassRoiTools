%=========================================================
% 
%=========================================================

function [NPICALC,err] = CalcMnr_v1c_Func(NPICALC,INPUT)

Status2('busy','Calculate Measurment2Noise Ratio',2);
Status2('done','',3);

err.flag = 0;
err.msg = '';

%---------------------------------------------
% Get Input
%---------------------------------------------
CVCALC = NPICALC.CVCALC;
PSD = NPICALC.PSD;
PROJdgn = PSD.PROJdgn;
ROI = INPUT.ROI;
clear INPUT

%---------------------------------------------
% Image Info
%---------------------------------------------
pixdim = ROI.pixdim;
zf = (PROJdgn.fov./pixdim);

%---------------------------------------------
% ZeroFill PSD
%---------------------------------------------
psdmatwid = length(PSD.psd);
psdzf = zeros(zf);
if round(rem(psdmatwid,2)*1e6) == 0
    b1 = (zf(1)-psdmatwid)/2+1;
    t1 = b1+psdmatwid-1;
    b2 = (zf(2)-psdmatwid)/2+1;
    t2 = b1+psdmatwid-1;  
    b3 = (zf(3)-psdmatwid)/2+1;
    t3 = b1+psdmatwid-1;  
else
    b1 = (zf(1)/2)+1-(psdmatwid-1)/2;
    t1 = (zf(1)/2)+1+(psdmatwid-1)/2;
    b2 = (zf(2)/2)+1-(psdmatwid-1)/2;
    t2 = (zf(2)/2)+1+(psdmatwid-1)/2;
    b3 = (zf(3)/2)+1-(psdmatwid-1)/2;
    t3 = (zf(3)/2)+1+(psdmatwid-1)/2;
end
psdzf(b1:t1,b2:t2,b3:t3) = PSD.psd;
%--
figure(1000); hold on;
plot(squeeze(psdzf(:,zf(2)/2+1,zf(3)/2+1)),'b');
plot(squeeze(psdzf(zf(2)/2+3,:,zf(3)/2+1)),'g');
plot(squeeze(psdzf(zf(2)/2+1,zf(3)/2+1,:)),'r');
%--

% - testing
% load('E:\Trajectories\CalfSkin47\F80_V10_E1200_T12_N015_B2\_SimTesting\IMG_PsdAttempt.mat');
% psdzf = abs(saveData.IMG.Im)/80;
% psdzf = permute(psdzf,[2 1 3]);
% plot(squeeze(psdzf(:,zf(2)/2+1,zf(3)/2+1)),'b');
% plot(squeeze(psdzf(zf(2)/2+3,:,zf(3)/2+1)),'g');
% plot(squeeze(psdzf(zf(2)/2+1,zf(3)/2+1,:)),'r');

%---------------------------------------------
% Restore Image FoV (if needed)
%---------------------------------------------
sz = size(ROI.roimask);
if sz(1) < zf(1)
    bot = (zf-sz)/2+1;
    top = bot+sz-1;
    roimask = zeros(zf);
    roimask(bot(1):top(1),bot(2):top(2),bot(3):top(3)) = ROI.roimask;
else
    bot = (sz-zf)/2+1;
    top = bot+zf-1;
    roimask = ROI.roimask(bot(1):top(1),bot(2):top(2),bot(3):top(3));   
end

%---------------------------------------------
% Rotate
%---------------------------------------------
if strcmp(ROI.drawroiorient,'Axial')
    roimask = squeeze(permute(roimask,[2 1 3]));
elseif strcmp(ROI.drawroiorient,'Sagittal')
    roimask = squeeze(permute(roimask,[3 2 1]));
elseif strcmp(ROI.drawroiorient,'Coronal')
    roimask = squeeze(permute(roimask,[2 3 1]));
end
%--
figure(1001); hold on;
plot(squeeze(roimask(:,zf(2)/2+1,zf(3)/2+1)),'b');
plot(squeeze(roimask(zf(2)/2+1,:,zf(3)/2+1)),'g');
plot(squeeze(roimask(zf(2)/2+1,zf(3)/2+1,:)),'r');
%--

%---------------------------------------------
% Calculate CV
%---------------------------------------------
func = str2func([NPICALC.cvcalcfunc,'_Func']);  
INPUT.psd = psdzf;
INPUT.kmatvol = PSD.kmatvol;                          
INPUT.roi = roimask;
[CVCALC,err] = func(CVCALC,INPUT);
if err.flag
    return
end
clear INPUT;

%---------------------------------------------
% Calculate NPI
%---------------------------------------------
NPICALC.cv = CVCALC.cv;
NPICALC.vinvox = zf(1)*zf(2)*zf(3)/PSD.kmatvol;                         % interp voxels in one real voxel.
NPICALC.mroi = sum(roimask(:));
NPICALC.nishroi = ROI.roivol/((PROJdgn.vox/10)^3/PROJdgn.elip);
NPICALC.nroi = NPICALC.mroi/NPICALC.vinvox;
NPICALC.volume = ROI.roivol;                        % in cm^3
NPICALC.siv = NPICALC.nroi/NPICALC.cv; 
NPICALC.mnr = NPICALC.snr * sqrt(NPICALC.siv);

NPICALC.return = NPICALC.mnr;
NPICALC.label = {'MNR'};

%---------------------------------------------
% Panel Output
%--------------------------------------------- 
Panel(1,:) = {'',NPICALC.method,'Output'};
Panel(2,:) = {'Volume (cm3)',NPICALC.volume,'Output'};
Panel(3,:) = {'Number ''Voxels'' in Roi (From (1/2kmax)^3)',NPICALC.nishroi,'Output'};
Panel(4,:) = {'Number Voxels in Roi (From Spherical TF)',NPICALC.nroi,'Output'};
Panel(5,:) = {'CorrelationVolume (Voxels)',NPICALC.cv,'Output'};
Panel(6,:) = {'Effective Statistically Independent Voxels',NPICALC.siv,'Output'};
Panel(7,:) = {'MNR',NPICALC.mnr,'Output'};
PanelOutput = cell2struct(Panel,{'label','value','type'},2);
NPICALC.Panel = Panel;
NPICALC.PanelOutput = PanelOutput;
NPICALC.ExpDisp = PanelStruct2Text(NPICALC.PanelOutput);

%NPICALC.ExpDisp = ['(',ROI.roiname,')   ',NPICALC.label{1},':  +/-',num2str(NPICALC.npi95)];

NPICALC.saveable = 'yes';
NPICALC.name = 'Mnr';

Status2('done','',2);
Status2('done','',3);
