%=========================================================
% (v1d) 
%      - Use Gridded PSD
%=========================================================

function [SCRPTipt,NPICALC,err] = CalcMnr_v1d(SCRPTipt,NPICALCipt)

Status2('busy','Calculate Noise Error Interval',2);
Status2('done','',3);

err.flag = 0;
err.msg = '';
NPICALC = struct();

%---------------------------------------------
% Tests
%---------------------------------------------
CallingLabel = NPICALCipt.Struct.labelstr;
if not(isfield(NPICALCipt,[CallingLabel,'_Data']))
    if isfield(NPICALCipt.('PSD_File').Struct,'selectedfile')
        file = NPICALCipt.('PSD_File').Struct.selectedfile;
        if not(exist(file,'file'))
            err.flag = 1;
            err.msg = '(Re) Load PSD File';
            ErrDisp(err);
            return
        else
            Status2('busy','(Re) Load PSF_File',2);
            load(file);
            NPICALCipt.([CallingLabel,'_Data']).('PSD_File_Data') = saveData;
        end
    else
        err.flag = 1;
        err.msg = '(Re) Load PSD File';
        ErrDisp(err);
        return
    end
    if isfield(NPICALCipt.('Imp_File').Struct,'selectedfile')
        file = NPICALCipt.('Imp_File').Struct.selectedfile;
        if not(exist(file,'file'))
            err.flag = 1;
            err.msg = '(Re) Load Imp File';
            ErrDisp(err);
            return
        else
            Status2('busy','(Re) Load PSF_File',2);
            load(file);
            NPICALCipt.([CallingLabel,'_Data']).('Imp_File_Data') = saveData;
        end
    else
        err.flag = 1;
        err.msg = '(Re) Load Imp File';
        ErrDisp(err);
        return
    end
end

%---------------------------------------------
% Return Panel Input
%---------------------------------------------
NPICALC.method = NPICALCipt.Func;
NPICALC.snr = str2double(NPICALCipt.('Snr'));
NPICALC.cvcalcfunc = NPICALCipt.('CVcalcfunc').Func; 
NPICALC.PSD = NPICALCipt.([CallingLabel,'_Data']).('PSD_File_Data').IMG;
NPICALC.IMP = NPICALCipt.([CallingLabel,'_Data']).('Imp_File_Data').IMP;

%---------------------------------------------
% Get Working Structures from Sub Functions
%---------------------------------------------
CallingFunction = NPICALCipt.Struct.labelstr;
CVCALCipt = NPICALCipt.('CVcalcfunc');
if isfield(NPICALC,([CallingFunction,'_Data']))
    if isfield(NPICALCipt.NPICALCfunc_Data,('CVcalcfunc_Data'))
        CVCALCipt.CVcalcfunc_Data = NPICALCipt.NPICALCfunc_Data.CVcalcfunc_Data;
    end
end

%------------------------------------------
% Function Info
%------------------------------------------
func = str2func(NPICALC.cvcalcfunc);           
[SCRPTipt,CVCALC,err] = func(SCRPTipt,CVCALCipt);
if err.flag
    return
end

%------------------------------------------
% Return
%------------------------------------------
NPICALC.CVCALC = CVCALC;

Status2('done','',2);
Status2('done','',3);
