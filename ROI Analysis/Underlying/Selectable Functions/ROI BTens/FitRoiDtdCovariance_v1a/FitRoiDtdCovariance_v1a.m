%=========================================================
% (v1a) 
%      
%=========================================================

function [SCRPTipt,CALC,err] = FitRoiDtdCovariance_v1a(SCRPTipt,CALCipt)

Status2('busy','Fit Roi Dtd-Covariance',2);
Status2('done','',3);

err.flag = 0;
err.msg = '';

%---------------------------------------------
% Return Panel Input
%---------------------------------------------
CALC.method = CALCipt.Func;

Status2('done','',2);
Status2('done','',3);
