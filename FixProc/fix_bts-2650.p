/*

$Revision$
$Author$
$Date$
$Workfile$
$Archive$

Утилита для BTS-2650. 
Установка в чеках, в которых не указан ТРК, номер ТРК и пистолета 

Автор: Белова М.М.
Дата создания: 03.08.2026
Author: 
Creation date: 

*/

{ utl/runpro.i }

def buffer buf_chk-doc for ub.chk-doc.
def buffer buf1_chk-doc for ub.chk-doc.
def buffer buf_chk-gds for ub.chk-gds.
def buffer buf1_chk-gds for ub.chk-gds.

def var vBCode as int extent 3 no-undo.
def var vPump as int extent 3 no-undo.
def var vNozzle as int no-undo.
def var vI as int no-undo.
def var v-chk-type as char no-undo.
def var vchg as log no-undo.

{ cmp/str-glbl.i  }

assign
    vBCode[1] = 115722
    vBCode[2] = 109787
    vBCode[3] = 161221           
    vPump[1] = 1
    vPump[2] = 2
    vPump[3] = 4
    vNozzle = 1
    .

for each buf_chk-doc no-lock where 
         buf_chk-doc.obj-type = "маг"
     and buf_chk-doc.obj-code = 947
     and buf_chk-doc.out-code = ?
     and buf_chk-doc.chk-date >= date("01/07/2026")
     and buf_chk-doc.chk-date <= date("31/07/2026")
     :
     vchg = no.
     for each buf_chk-gds no-lock where
              buf_chk-gds.doc-code = buf_chk-doc.doc-code  
         :
         do vI = 1 to 3:
            if buf_chk-gds.b-code = vBCode[vI] and 
               buf_chk-gds.pump = 0
            then do:
               find  first buf1_chk-gds where recid(buf1_chk-gds) = recid(buf_chk-gds)
               exclusive-lock no-wait no-error.
               if avail buf1_chk-gds then do:               
                  assign
                     buf1_chk-gds.pump = vPump[vI]
                     buf1_chk-gds.nozzle-code = vNozzle                      
                     buf1_chk-gds.is-error = no
                     vchg = yes                     
                     no-error.
               end.
            end.   
         end.         
     end. 
     if vchg then do:
         assign
             v-chk-type = replace(buf_chk-doc.office
                                , {&goods-err}
                                , '':U)
             v-chk-type = replace(v-chk-type, {&comma-char} + {&comma-char}, {&comma-char})
             v-chk-type = trim(v-chk-type, {&comma-char}) 
         .         
         find  first buf1_chk-doc where recid(buf1_chk-doc) = recid(buf_chk-doc)
           exclusive-lock no-wait no-error.
         if avail buf1_chk-doc then 
         assign   
            buf1_chk-doc.correct = yes
            buf1_chk-doc.office = v-chk-type
            no-error.     
     end.        
end.     
   

MESSAGE "Успешно!!!"
VIEW-AS ALERT-BOX.


