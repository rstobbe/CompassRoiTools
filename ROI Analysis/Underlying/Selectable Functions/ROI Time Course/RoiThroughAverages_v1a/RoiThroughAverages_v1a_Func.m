%=========================================================
% 
%=========================================================

function [FIT,err] = RoiThroughAverages_v1a_Func(FIT,INPUT)

Status2('busy','Roi Through Averages',2);
Status2('done','',3);

err.flag = 0;
err.msg = '';

%---------------------------------------------
% Process
%---------------------------------------------
% Array = [1 10 (100:109) 11 (110:119) 12 (120:129) 13 (130:139) 14 (140:149) 15 (150:159) 16 (160:169) 17 (170:179) 18 (180:189) 19 (190:199) ...
%          2 20 (200:209) 21 (210:219) 22 (220:229) 23 (230:239) 24 (240:249) 25 (250:259) 26 (260:269) 27 (270:279) 28 (280:289) 29 (290:299) ...
%          3 30 (300:309) 31 (310:319) 32 (320:329) 33 (330:339) 34 (340:349) 35 (350:359) 36 (360:369) 37 (370:379) 38 (380:389) 39 (390:399) ...
%          4 40 (400:409) 41 (410:419) 42 (420:429) 43 (430:439) 44 (440:449) 45 (450:459) 46 (460:469) 47 (470:479) 48 (480:489) 49 (490:499) ...
%          5 50 (500:509) 51 (510:519) 52 (520:529) 53 (530:539) 54 (540:549) 55 (550:559) 56 (560:569) 57 (570:579) 58 (580:589) 59 (590:599) ...
%          6 60 (600:609) 61 (610:619) 62 (620:629) 63 (630:639) 64 (640:649) 65 (650:659) 66 (660:669) 67 (670:679) 68 (680:689) 69 (690:699) ...
%          7 70 (700:709) 71 (710:719) 72 (720:729) 73 (730:739) 74 (740:749) 75 750 (76:79) 8 (80:89) 9 (90:99)];
% figure(34234);
% plot(Array);

%---------------------------------------------
% Get Input
%---------------------------------------------
ROI = INPUT.ROI;
if isfield(INPUT,'IMAGEANLZ')
    sz = IMAGEANLZ.GetBaseImageSize([]);
    Len = sz(6);
    if Len == 1
        err.flag = 1;
        err.msg = 'Not arrayed image';
        return
    end
    for n = 1:Len
        IMAGEANLZ.SetDim6(n);
%        RoiVals(n) = mean(abs(ROI.GetComplexROIDataArray(IMAGEANLZ)));
%        ROI_CplxAve(n) = mean(ROI.GetComplexROIDataArray(IMAGEANLZ));
%        ROI_AbsCplxAve(n) = abs(mean(ROI.GetComplexROIDataArray(IMAGEANLZ)));
    end
else
    sz = size(INPUT.IMG.Im);
    Len = sz(6);
    if Len == 1
        err.flag = 1;
        err.msg = 'Not arrayed image';
        return
    end
    for n = 1:Len
%========
        Im = squeeze(INPUT.IMG.Im(:,:,:,:,:,n));
        %Im = squeeze(INPUT.IMG.Im(:,:,:,:,:,Array(n)));  
%========        
%        RoiVals(n) = mean(abs(Im(logical(ROI.roimask))));
%        RoiVals(n) = mean(Im(logical(ROI.roimask)));
%        RoiVals(n) = abs(mean(Im(logical(ROI.roimask))));
        RoiVals(n) = abs(mean(Im(logical(ROI.roimask))));
    end
end
     
%---------------------------------------------
% Process
%---------------------------------------------
RelRoiVals = RoiVals/abs(mean(RoiVals));

Slope = [ones(Len,1) (0:Len-1).']\abs(RelRoiVals).'
mdl = fitlm((0:Len-1),abs(RelRoiVals));
[b,bint,r,rint,stats] = regress(abs(RelRoiVals).',[ones(Len,1) (0:Len-1).']);

paradigm1 = repmat(1.4,[25,1]);
paradigm0 = repmat(0.6,[25,1]);
paradigm = repmat([paradigm0;paradigm1],[15,1]);

figure(12341234); hold on;
plot((0:Len-1),abs(RelRoiVals),'m');
plot((0:Len-1),Slope(1)+(0:Len-1)*Slope(2),'k');
plot((0:Len-1),paradigm,'b');
xlabel('Scan Number');
ylabel('Relative Signal');



%---------------------------------------------
% Plot
%---------------------------------------------
%test = isoutlier(abs(RelRoiVals))

for n = 1:50
    %Vals = RelRoiVals((n-1)+(1:50:750));
    Vals = RelRoiVals((n-1)+(51:50:750));
    %PdgmVal(n) = abs(mean(Vals));
    PdgmVal(n) = abs(mean(abs(Vals)));
end

figure(12341235); hold on;
plot(PdgmVal);
% plot(abs(Deriv));

% [h,p] = ttest2(PdgmVal(1:25),PdgmVal(26:50))    
% [h,p] = ttest(PdgmVal(1:25),PdgmVal(26:50))    
[h,p] = ttest2(PdgmVal(2:26),[PdgmVal(27:50) PdgmVal(1)])    
[h,p] = ttest(PdgmVal(2:26),[PdgmVal(27:50) PdgmVal(1)])  
% [h,p] = vartest2(PdgmVal(1:25),PdgmVal(26:50))                                         % two-sample F-test    

Rest = mean(PdgmVal(1:25))
Task = mean(PdgmVal(26:50))

Pdm0 = [-1*ones(1,25) 1*ones(1,25)];
Pdm0(1:2) = -2;
Pdm0(26:27) = 2;
[rho0,pval0] = corr(PdgmVal.',Pdm0.')

Pdm = repmat(Pdm0,[1,15]);
[rho,pval] = corr(RelRoiVals(101:end).',Pdm(101:end).')

FIT.ExpDisp = '';
FIT.saveable = 'no';
FIT.label = '';

Status2('done','',2);
Status2('done','',3);
