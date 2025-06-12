%=========================================================
% (v1b) 
%      
%=========================================================

function [SCRPTipt,EXPORT,err] = ExportRoiMeanImageArray_v1b(SCRPTipt,EXPORTipt)

Status2('busy','Plot Roi Distribution',2);
Status2('done','',3);

err.flag = 0;
err.msg = '';

%---------------------------------------------
% Return Panel Input
%---------------------------------------------
EXPORT.method = EXPORTipt.Func;
EXPORT.type = EXPORTipt.Type;

Status2('done','',2);
Status2('done','',3);
