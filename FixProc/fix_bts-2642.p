/*

$Revision$
$Author$
$Date$
$Workfile$
$Archive$

Утилита для BTS-2642. 
Исправление распределения платежей - чек в одном порядке смены, а платежи в другом. 

Автор: Белова М.М.
Дата создания: 27.07.2026
Author: 
Creation date: 

*/

{ utl/runpro.i }

define buffer buf_chk-gds-pay for ub.chk-gds-pay .
define buffer buf_chk for ub.chk-doc .

do transaction:

    for each  buf_chk no-lock where 
              buf_chk.obj-type = "маг" 
          and buf_chk.obj-code = 100
          and buf_chk.shift-date = date("17/07/26") 
          and buf_chk.shift-num = 3
          and buf_chk.pay-desk = 3 :               
       for each  buf_chk-gds-pay exclusive-lock where
                 buf_chk-gds-pay.doc-code   = buf_chk.doc-code :
           if buf_chk.shift-num <> buf_chk-gds-pay.shift-num
           then buf_chk-gds-pay.shift-num = buf_chk.shift-num.          
       end.
    end.      
end.    

MESSAGE "Успешно!!!"
VIEW-AS ALERT-BOX.


