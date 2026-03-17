%=========================================================
% 
%=========================================================

function [CALC,err] = FitAveRoiPa2Sim_v2c_Func(CALC,INPUT)

Status2('busy','FitAveRoiPa2Sim',2);
Status2('done','',3);

err.flag = 0;
err.msg = '';

%---------------------------------------------
% Get Input
%---------------------------------------------
ROI = INPUT.ROI;
if isfield(INPUT,'IMAGEANLZ')
    IMAGEANLZ = INPUT.IMAGEANLZ;
    sz = IMAGEANLZ.GetBaseImageSize([]);
    if sz(4) == 1
        err.flag = 1;
        err.msg = 'Not arrayed diffusion image';
        return
    end
    for n = 1:sz(4)
        IMAGEANLZ.SetDim4(n);
        S(n,1) = mean(ROI.GetROIDataArray(IMAGEANLZ));
    end
    ImageName = GetImageName(IMAGEANLZ);
    ImagePath = GetImagePath(IMAGEANLZ);
else
    sz = size(INPUT.IMG.Im);
    if length(sz) == 3 
        err.flag = 1;
        err.msg = 'Not arrayed diffusion image';
        return
    end
    if sz(4) == 1
        err.flag = 1;
        err.msg = 'Not arrayed diffusion image';
        return
    end
    for n = 1:sz(4)
        Im = INPUT.IMG.Im(:,:,:,n);
        RoiSig(1,n) = mean(Im(logical(ROI.roimask)));
    end
    ImageName = INPUT.IMG.name;
    ImagePath = INPUT.IMG.path;
end

%---------------------------------------------
% Load xps
%---------------------------------------------
[~,Name,~] = fileparts(ImageName);
out = load([ImagePath,Name,'_xps.mat']);
xps = out.xps;
Ltex = [1 6 11];
Ltey = [2 7 12];
Ltez = [3 8 13];
Ste = [4 5 9 10 14];

%---------------------------------------------
% Plot
%---------------------------------------------
% fh = figure; hold on; box on;
% plot(xps.b(Ltex)/1e6,RoiSig(:,Ltex),'b*');
% plot(xps.b(Ltey)/1e6,RoiSig(:,Ltey),'c*');
% plot(xps.b(Ltez)/1e6,RoiSig(:,Ltez),'g*');
% plot(xps.b(Ste)/1e6,RoiSig(:,Ste),'r*');
% hAx = gca;
% hAx.YScale = 'log';

%---------------------------------------------
% Load Simulation
%---------------------------------------------
%load('E:\Bam\Simulation\ResultsCompartment\VfItp4Rad1Ba2.mat');
%load('E:\Bam\Simulation\ResultsCompartment\VfItp4Rad3Ba2.mat');
load('H:\Bam\Simulation\ResultsCompartment\VfItp6Rad4Ba2.mat');
%-------
% DiIntra = 2.3;
% DiExtra = 2.3;
% ind = find(round(FIT.DiIntra*1e12) == round(DiIntra*1e3) & round(FIT.DiExtra*1e12) == round(DiExtra*1e3));
% FIT = FIT(ind,:);
%-------
% DiIntra = 2.3;
% DiExtra = 2.3;
% Rad = 2.5;
% ind = find(round(FIT.DiIntra*1e12) == round(DiIntra*1e3) & round(FIT.DiExtra*1e12) == round(DiExtra*1e3) & round(FIT.rad*1e3) == round(Rad*1e3));
% FIT = FIT(ind,:);
%-------
% DiExtra = 1.5;
% ind = find(round(FIT.DiExtra*1e12) == round(DiExtra*1e3));
% FIT = FIT(ind,:);
%-------
% DiIntra = 2.3;
% ind = find(round(FIT.DiIntra*1e12) == round(DiIntra*1e3));
% FIT = FIT(ind,:);
%-------
% Rad = 2.5;
% ind = find(round(FIT.rad*1e3) == round(Rad*1e3));
% FIT = FIT(ind,:);
%-------
% % Vf = 0.4;
% ind = find(round(FIT.vf*1e3) == round(Vf*1e3));
% FIT = FIT(ind,:);
%--------
SimData = single(FIT.CombinedNormSimData);
SimData = SimData(:,[2 5 8 11 12 3 6 9 13 14 4 7 10 15]);

%---------------------------------------------
% Normalize to Everything
%---------------------------------------------
% Indices = 1:14;
% b100MeanSig = mean(RoiSig(:,Indices),2);
% RoiSigNorm = RoiSig ./ repmat(b100MeanSig,[1,14]);
% b100MeanSim = mean(SimData(:,Indices),2);
% SimDataNorm = gpuArray(SimData ./ repmat(b100MeanSim,[1 14]));
%---------------------------------------------
% Normalize to b100
%---------------------------------------------
% b100Indices = 1:4;
% b100MeanSig = mean(RoiSig(:,b100Indices),2);
% RoiSigNorm = RoiSig ./ repmat(b100MeanSig,[1,14]);
% b100MeanSim = mean(SimData(:,b100Indices),2);
% SimDataNorm = gpuArray(SimData ./ repmat(b100MeanSim,[1 14]));
%---------------------------------------------
% Normalize Separately
%---------------------------------------------
% RoiSigNorm = zeros(size(RoiSig));
% RoiSigNorm(:,Ltex) = RoiSig(:,Ltex) ./ repmat(RoiSig(:,1),[1 3]);
% RoiSigNorm(:,Ltey) = RoiSig(:,Ltey) ./ repmat(RoiSig(:,2),[1 3]);
% RoiSigNorm(:,Ltez) = RoiSig(:,Ltez) ./ repmat(RoiSig(:,3),[1 3]);
% RoiSigNorm(:,Ste) = RoiSig(:,Ste) ./ repmat(RoiSig(:,4),[1 5]);
% SimDataNorm(:,Ltex)  = gpuArray(SimData(:,Ltex) ./ repmat(SimData(:,1),[1 3]));
% SimDataNorm(:,Ltey)  = gpuArray(SimData(:,Ltey) ./ repmat(SimData(:,2),[1 3]));
% SimDataNorm(:,Ltez)  = gpuArray(SimData(:,Ltez) ./ repmat(SimData(:,3),[1 3]));
% SimDataNorm(:,Ste)  = gpuArray(SimData(:,Ste) ./ repmat(SimData(:,4),[1 5]));
%---------------------------------------------
% Normalize Separately
%---------------------------------------------
RoiSigNorm = zeros(size(RoiSig));
MeanLtex = mean(RoiSig(:,Ltex),2);
MeanLtey = mean(RoiSig(:,Ltey),2);
MeanLtez = mean(RoiSig(:,Ltez),2);
MeanSte = mean(RoiSig(:,Ste),2);    
RoiSigNorm(:,Ltex) = RoiSig(:,Ltex) ./ repmat(MeanLtex,[1 3]);
RoiSigNorm(:,Ltey) = RoiSig(:,Ltey) ./ repmat(MeanLtey,[1 3]);
RoiSigNorm(:,Ltez) = RoiSig(:,Ltez) ./ repmat(MeanLtez,[1 3]);
RoiSigNorm(:,Ste) = RoiSig(:,Ste) ./ repmat(MeanSte,[1 5]);
MeanSimLtex = mean(SimData(:,Ltex),2);
MeanSimLtey = mean(SimData(:,Ltey),2);
MeanSimLtez = mean(SimData(:,Ltez),2);
MeanSimSte = mean(SimData(:,Ste),2);   
SimDataNorm(:,Ltex)  = gpuArray(SimData(:,Ltex) ./ repmat(MeanSimLtex,[1 3]));
SimDataNorm(:,Ltey)  = gpuArray(SimData(:,Ltey) ./ repmat(MeanSimLtey,[1 3]));
SimDataNorm(:,Ltez)  = gpuArray(SimData(:,Ltez) ./ repmat(MeanSimLtez,[1 3]));
SimDataNorm(:,Ste)  = gpuArray(SimData(:,Ste) ./ repmat(MeanSimSte,[1 5]));

%---------------------------------------------
% DeMean (as Matt)
%---------------------------------------------
% ldata = size(SimDataNorm,2);
% MeanSimDataNorm = mean(SimDataNorm,2);
% SimDataNorm = SimDataNorm - repmat(MeanSimDataNorm,[1 ldata]);
% ldata = size(RoiSigNorm,2);
% MeanRoiSigNorm = mean(RoiSigNorm,2);
% RoiSigNorm = RoiSigNorm - repmat(MeanRoiSigNorm,[1 ldata]);

%---------------------------------------------
% Fit N Best
%---------------------------------------------
Wgt = 1;
%----
% SimDataNormWgt = SimDataNorm;
% SimDataNormWgt(:,Ste) = Wgt*SimDataNorm(:,Ste);
% RoiSigNormWgt = RoiSigNorm;
% RoiSigNormWgt(:,Ste) = Wgt*RoiSigNorm(:,Ste);
%----
% Wgt = [6 6 6 6 6 12 12 12 6 6 22 22 22 6];
% Wgt = sqrt(Wgt);
Wgt0 = log((0.01+RoiSig)./RoiSig);
Wgt0 = Wgt0/Wgt0(1);
Wgt = [1 1 1 1 1.35 1.75 1.75 1.75 1.75 2.35 2.75 2.75 2.75 2.75];          % Emperical from log-based Wgt assessed over healthy/lesion
SimDataNormWgt = Wgt.*SimDataNorm;
% SimDataNormWgt = repmat(Wgt,length(SimDataNorm),1).*SimDataNorm;
RoiSigNormWgt= Wgt.*RoiSigNorm;
%----
OutAvePts = 100; 
OutAvePowParam = 4;  
[inds,Dist] = knnsearch(SimDataNormWgt,RoiSigNormWgt,'Distance','euclidean','K',OutAvePts);
DistWeight = (1./(Dist.^OutAvePowParam)).';
Rad = sum(FIT.rad(inds).*DistWeight,1)./sum(DistWeight,1)    
Vf = sum(FIT.vf(inds).*DistWeight,1)./sum(DistWeight,1)
Amp = sum(FIT.amp(inds).*DistWeight,1)./sum(DistWeight,1)
DiIntra = sum(FIT.DiIntra(inds).*DistWeight,1)./sum(DistWeight,1)*1e9;
DiExtra = sum(FIT.DiExtra(inds).*DistWeight,1)./sum(DistWeight,1)*1e9;
Test = sum(SimDataNormWgt(inds,:).*repmat(DistWeight,[1,14]),1)./sum(DistWeight,1);
Resid = RoiSigNormWgt - Test;

% ind = inds(1);
% Test0 = SimDataNormWgt(ind,:);
% Resid0 = RoiSigNormWgt - Test0;
% Rad0 = FIT.rad(ind);
% Vf0 = FIT.vf(ind);
% Amp0 = FIT.amp(ind);
% DiIntra0 = FIT.DiIntra(ind)*1e9;
% DiExtra0 = FIT.DiExtra(ind)*1e9;

ParamArray = gpuArray(cat(2,FIT.rad,FIT.vf,FIT.amp,FIT.DiIntra*1e9,FIT.DiExtra*1e9));

RadArr = uniquetol(FIT.rad,0.01);
VfArr = uniquetol(FIT.vf,0.01);
AmpArr = uniquetol(FIT.amp,0.01);    
DiIntraArr = uniquetol(FIT.DiIntra,0.01)*1e9;  
DiExtraArr = uniquetol(FIT.DiExtra,0.01)*1e9;  

iRad = knnsearch(RadArr,Rad,'K',1);
iVf = knnsearch(VfArr,Vf,'K',1);
iAmp = knnsearch(AmpArr,Amp,'K',1);
iDiIntra = knnsearch(DiIntraArr,DiIntra,'K',1);
iDiExtra = knnsearch(DiExtraArr,DiExtra,'K',1);

Rad0 = RadArr(iRad);
Vf0 = VfArr(iVf);
Amp0 = AmpArr(iAmp);
DiIntra0 = DiIntraArr(iDiIntra);
DiExtra0 = DiExtraArr(iDiExtra);
[ind,Dist] = knnsearch(ParamArray,gpuArray([Rad0 Vf0 Amp0 DiIntra0 DiExtra0]),'Distance','euclidean','K',1);
Test0 = SimDataNormWgt(ind,:);

D = 1;
if iRad > length(RadArr)-D
    [ind,DistRad] = knnsearch(ParamArray,gpuArray([RadArr(iRad-D) Vf0 Amp0 DiIntra0 DiExtra0]),'Distance','euclidean','K',1);
    DeltaSigRad = SimDataNormWgt(ind,:) - Test0;
    DeltaRad = RadArr(iRad-D)-Rad0;
    PdRad = DeltaSigRad/DeltaRad;
else    
    [ind,DistRad] = knnsearch(ParamArray,gpuArray([RadArr(iRad+D) Vf0 Amp0 DiIntra0 DiExtra0]),'Distance','euclidean','K',1);
    DeltaSigRad = SimDataNormWgt(ind,:) - Test0;
    DeltaRad = RadArr(iRad+D)-Rad0;
    PdRad = DeltaSigRad/DeltaRad;
end
[ind,DistVf] = knnsearch(ParamArray,gpuArray([Rad0 VfArr(iVf+D) Amp0 DiIntra0 DiExtra0]),'Distance','euclidean','K',1);
DeltaSigVf = SimDataNormWgt(ind,:) - Test0;
DeltaVf = VfArr(iVf+D)-Vf0;
PdVf = DeltaSigVf/DeltaVf;
[ind,DistAmp] = knnsearch(ParamArray,gpuArray([Rad0 Vf0 AmpArr(iAmp+D) DiIntra0 DiExtra0]),'Distance','euclidean','K',1);
DeltaSigAmp = SimDataNormWgt(ind,:) - Test0;
DeltaAmp = AmpArr(iAmp+D)-Amp0;
PdAmp = DeltaSigAmp/DeltaAmp;
if iDiIntra > length(DiIntraArr)-D
    [ind,DistDiIntra] = knnsearch(ParamArray,gpuArray([Rad0 Vf0 Amp0 DiIntraArr(iDiIntra-D) DiExtra0]),'Distance','euclidean','K',1);
    DeltaSigDiIntra = SimDataNormWgt(ind,:) - Test0;
    DeltaDiIntra = DiIntraArr(iDiIntra-D)-DiIntra0;
    PdDiIntra = DeltaSigDiIntra/DeltaDiIntra;
else
    [ind,DistDiIntra] = knnsearch(ParamArray,gpuArray([Rad0 Vf0 Amp0 DiIntraArr(iDiIntra+D) DiExtra0]),'Distance','euclidean','K',1);
    DeltaSigDiIntra = SimDataNormWgt(ind,:) - Test0;
    DeltaDiIntra = DiIntraArr(iDiIntra+D)-DiIntra0;
    PdDiIntra = DeltaSigDiIntra/DeltaDiIntra;
end
[ind,DistDiExtra] = knnsearch(ParamArray,gpuArray([Rad0 Vf0 Amp0 DiIntra0 DiExtraArr(iDiExtra+D)]),'Distance','euclidean','K',1);
DeltaSigDiExtra = SimDataNormWgt(ind,:) - Test0;
DeltaDiExtra = DiExtraArr(iDiExtra+D)-DiExtra0;
PdDiExtra = DeltaSigDiExtra/DeltaDiExtra;

Jac = cat(1,PdRad,PdVf,PdAmp,PdDiIntra,PdDiExtra)
SigSqr = (Resid*Resid')/(14-5)                 % N - p
CovMat = SigSqr*inv(Jac*Jac')

SE = sqrt(diag(CovMat))
CI = 1.96*SE                            % 95% CI



Rad = FIT.rad(inds);
Vf = FIT.vf(inds);
Amp = FIT.amp(inds);
DiIntra = FIT.DiIntra(inds);
DiExtra = FIT.DiExtra(inds);

figure(2000); 
subplot(2,3,1); hold on; plot(Rad);
subplot(2,3,2); hold on; plot(Vf);
subplot(2,3,3); hold on; plot(Amp);
subplot(2,3,4); hold on; plot(DiIntra);
subplot(2,3,5); hold on; plot(DiExtra);
subplot(2,3,6); hold on; plot(Dist);

%---------------------------------------------
% Plot
%---------------------------------------------
fh = figure; hold on; box on;
plot(xps.b(Ltex)/1e6,RoiSigNorm(:,Ltex),'b*');
plot(xps.b(Ltey)/1e6,RoiSigNorm(:,Ltey),'c*');
plot(xps.b(Ltez)/1e6,RoiSigNorm(:,Ltez),'g*');
plot(xps.b(Ste)/1e6,RoiSigNorm(:,Ste),'r*');
hAx = gca;
hAx.YScale = 'log';
%ylim([0.35 1.05]);
% ylim([0.2 1.05]);

fh.Position = [1000 1000 400 300];

TestNum = 1;
FitSimDataNorm = SimDataNorm(inds(TestNum),:);

plot(xps.b(Ltex)/1e6,FitSimDataNorm(Ltex),'b');
plot(xps.b(Ltey)/1e6,FitSimDataNorm(Ltey),'c');
plot(xps.b(Ltez)/1e6,FitSimDataNorm(Ltez),'g');
plot(xps.b(Ste)/1e6,FitSimDataNorm(Ste),'r');

%---------------------------------------------
% Residual
%---------------------------------------------
Resid = RoiSigNorm - FitSimDataNorm;
Sse = sum(Resid.^2);
Dist0 = sqrt(Sse);
% Dfe = 14 - 5;
Dfe = 14;
Mse = Sse/Dfe;
SqMse = sqrt(Mse);               % standard deviation around fitted points...

%----
% Mse0 = (Dist(1)^2)/Dfe;
% Rmse = sqrt(Mse0);
%----

figure(1001); hold on;
plot(xps.b(Ltex)/1e6,Resid(Ltex),'b*');
plot(xps.b(Ltey)/1e6,Resid(Ltey),'c*');
plot(xps.b(Ltez)/1e6,Resid(Ltez),'g*');
plot(xps.b(Ste)/1e6,Resid(Ste),'r*');

%---------------------------------------------
% Output Weighted Average
%---------------------------------------------
powparam = 4;
DistWeight = 1./(Dist.^powparam);
Rad = sum(FIT.rad(inds).'.*DistWeight,2)./sum(DistWeight,2)    
Vf = sum(FIT.vf(inds).'.*DistWeight,2)./sum(DistWeight,2)
Amp = sum(FIT.amp(inds).'.*DistWeight,2)./sum(DistWeight,2)
DiIntra = sum(FIT.DiIntra(inds).'.*DistWeight,2)./sum(DistWeight,2)
DiExtra = sum(FIT.DiExtra(inds).'.*DistWeight,2)./sum(DistWeight,2)
EffDist = sum(Dist.*DistWeight,2)./sum(DistWeight,2)
EffRmse = sqrt((EffDist^2)/14)

%---------------------------------------------
% Return for Save
%---------------------------------------------

CALC.name = 'Fit';
CALC.saveable = 0;
CALC.label = '';

Panel(1,:) = {'','','Output'};
Panel(2,:) = {'',CALC.method,'Output'};
CALC.Panel = Panel;

Status2('done','',2);
Status2('done','',3);
