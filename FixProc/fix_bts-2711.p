block-level on error undo, throw.
/*

$Revision$
$Author$
$Date$
$Workfile$
$Archive$

Утилита для BTS-2711. 
Изменение значения НП адреса локального модуля для всех секция ГИС МТ с v1 на v2

Автор: Белова М.М.
Дата создания: 03.08.2026
Author: 
Creation date: 

*/

{ utl/runpro.i }
{ cmp/trg-def.i  }

define variable mOk as logical no-undo.
 
function ChgV1 return logical
    ():
     
    define variable vOk as logical no-undo.    
    define buffer thbj-attr for ub.thbj-attr.         
    
    do trans:  
        vOk = true.
        for each thbj-attr where thbj-attr.upper-prop-code eq {&attr-gisMT}
                             and thbj-attr.prop-code       eq {&attr-gisMT_OflineAdress}                           
        exclusive-lock:        
           if R-INDEX(thbj-attr.property-value-character,"/v1") > 0
           then do:
              thbj-attr.property-value-character = substring(thbj-attr.property-value-character, 1, R-INDEX(thbj-attr.property-value-character,"/v1") ) + "v2" .
           end.   
        end.                
    end.
    return vOk.
end.

/* меняем во свех секциях, разрешен запуск только на ТБД */
if g#db-num = 0 
   then mOk = ChgV1().
else MESSAGE "Утилиту разрешено запускать только на ТБД!"
     VIEW-AS ALERT-BOX.
 
if mOk then
    MESSAGE "Успешно!!!"
       VIEW-AS ALERT-BOX.
