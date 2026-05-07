;-------------------A GUI Program for Spatiotemporal fusion----------------------------------

;--------------Xuehong Chen @ 2020/07------------------------------------------
;adding preprocessing of reprojection and cutting ; Xuehong Chen@ 2024/12

PRO Input_Mfile, event
  filters = [['*.*']]
  Mfile_new=dialog_pickfile(/multiple_files,Filter = filters)
  If Mfile_new[0] eq '' then return
  nonhdr=where(strmatch(Mfile_new,'*.hdr') eq 0)
  Mfile_new=Mfile_new[nonhdr]
  widget_control,event.top,get_uvalue=infoptr
  info=*infoptr
  Mfile=info.Mpath
  Mfile_new_num=n_elements (Mfile_new)
  offsetnum= min (where  (info.Mpath eq ''))
  Mfile[offsetnum:offsetnum+Mfile_new_num-1]=Mfile_new
  info.Mpath=Mfile
  *infoptr=info
  widget_control,event.top,set_uvalue=infoptr
  Mfile_name=FILE_BASENAME(info.Mpath)
  displaynum= min (where  (Mfile eq '')) -1
  widget_control,info.List_M,SET_VALUE=Mfile_name[0:displaynum]
END

PRO Input_Tfile, event
  filters = [['*.*']]
  widget_control,event.top,get_uvalue=infoptr
  info=*infoptr
  if info.Mpath[0] eq '' then return
  Currentselect = WIDGET_INFO(info.List_M, /LIST_SELECT )
  if Currentselect eq -1 then return
  Tfile0=dialog_pickfile(Filter = filters)
  If Tfile0 eq '' then return
  Tfile=info.Tpath
  Mfile=info.Mpath
  Tfile[Currentselect]=Tfile0
  Tfile_name=FILE_BASENAME(Tfile)
  displaynum= min (where  (Mfile eq '')) -1
  info.Tpath=Tfile
  *infoptr=info
  widget_control,event.top,set_uvalue=infoptr
  widget_control,info.List_T,SET_VALUE=Tfile_name[0:displaynum]
END


PRO Input_MDeletet, event
  widget_control,event.top,get_uvalue=infoptr
  info=*infoptr
  Tfile=info.Tpath
  Mfile=info.Mpath
  Currentselect = WIDGET_INFO(info.List_M, /LIST_SELECT )
  if Currentselect lt 0 then return
  Tfile[Currentselect:98]=Tfile[Currentselect+1:99]
  Mfile[Currentselect:98]=Mfile[Currentselect+1:99]
  Tfile_name=FILE_BASENAME(Tfile)
  Mfile_name=FILE_BASENAME(Mfile)
  displaynum= min (where  (Mfile eq '')) -1
  info.Tpath=Tfile
  info.Mpath=Mfile
  *infoptr=info
  widget_control,event.top,set_uvalue=infoptr
  if displaynum lt 0 then begin
    widget_control,info.List_T,SET_VALUE=''
    widget_control,info.List_M,SET_VALUE=''
  endif else begin
    widget_control,info.List_T,SET_VALUE=Tfile_name[0:displaynum]
    widget_control,info.List_M,SET_VALUE=Mfile_name[0:displaynum]
  endelse
END

PRO Input_TDeletet, event
  widget_control,event.top,get_uvalue=infoptr
  info=*infoptr
  Tfile=info.Tpath
  Mfile=info.Mpath
  Currentselect = WIDGET_INFO(info.List_T, /LIST_SELECT )
  if (Currentselect lt 0)  then return
  if (Tfile[Currentselect] eq '') then return
  Tfile[Currentselect:98]=Tfile[Currentselect+1:99]
  Tfile_name=FILE_BASENAME(Tfile)
  displaynum= min (where  (Mfile eq '')) -1
  info.Tpath=Tfile
  *infoptr=info
  widget_control,event.top,set_uvalue=infoptr
  if displaynum lt 0 then begin
    widget_control,info.List_T,SET_VALUE=''
    widget_control,info.List_M,SET_VALUE=''
  endif else begin
    widget_control,info.List_T,SET_VALUE=Tfile_name[0:displaynum]
  endelse
END


PRO Input_output, event
  Output_File = Dialog_PickFile(Title = 'Output file...',/DIRECTORY)
  if (Output_File eq '') then return
  widget_control,event.top,get_uvalue=infoptr
  info=*infoptr
  info.Output=Output_File
  widget_control,info.Output_path,SET_VALUE=Output_File
  *infoptr=info
  widget_control,event.top,set_uvalue=infoptr
END

PRO Input_STARFM, event
  widget_control,event.top,get_uvalue=infoptr
  info=*infoptr
  if event.select eq 1  then info.Method=1
  ;widget_control,info.Similar_pixel_num,/SENSITIVE
  widget_control,info.Cnum,/SENSITIVE
  widget_control,info.Similar_pixel_num,SENSITIVE=0
  *infoptr=info

  widget_control,event.top,set_uvalue=infoptr


END

PRO Input_ESTARFM, event
  widget_control,event.top,get_uvalue=infoptr
  info=*infoptr
  if event.select eq 1  then info.Method=2
  widget_control,info.Cnum,/SENSITIVE
  widget_control,info.Similar_pixel_num,/SENSITIVE

  *infoptr=info
  widget_control,event.top,set_uvalue=infoptr
END

PRO Input_FSDAF, event
  widget_control,event.top,get_uvalue=infoptr
  info=*infoptr
  if event.select eq 1  then info.Method=3
  widget_control,info.Similar_pixel_num,/SENSITIVE
  widget_control,info.Cnum,/SENSITIVE

  *infoptr=info
  widget_control,event.top,set_uvalue=infoptr
END

PRO Input_FitFC, event
  widget_control,event.top,get_uvalue=infoptr
  info=*infoptr
  if event.select eq 1  then info.Method=4
  widget_control,info.Similar_pixel_num,/SENSITIVE
  widget_control,info.Cnum,SENSITIVE=0
  *infoptr=info
  widget_control,event.top,set_uvalue=infoptr
END


PRO Input_event, event
END


PRO Input_run, event
  widget_control,event.top,get_uvalue=infoptr
  info=*infoptr
  widget_control,info.Cnum,GET_VALUE=num_class
  widget_control,info.Searchwindow,GET_VALUE=winsize
 widget_control,info.DN_min,GET_VALUE=DN_min
 widget_control,info.DN_max,GET_VALUE=DN_max
 widget_control,info.similar_pixel_num,GET_VALUE=similar_pixel_number




  If winsize eq '' then begin
    Result = DIALOG_MESSAGE( 'Please Input the searching window size',/ERROR ,title='Blending Error')
    return
  endif

  If info.output eq '' then begin
    Result = DIALOG_MESSAGE( 'Please select the output path',/ERROR ,title='Blending Error')
    return
  endif

  Checknum= min (where  (info.Mpath eq ''))-1

  widget_control,event.top,/destroy

  Mpath=info.Mpath[0:Checknum]
  Tpath=info.Tpath[0:Checknum]
  Opath=info.output
  Method=info.Method

  Methods=['STARFM','ESTARFM','FSDAF','Fit-FC']
  
  ;If num_class eq '' and Method eq 4 then begin
   ; Result = DIALOG_MESSAGE( 'Please Input the number of classes',/ERROR ,title='Blending Error')
    ;return
  ;endif
  print,'number of class:', num_class
  print,'moving window size:', winsize
  print,'Coarse image files:',Mpath
  print,'Fine image files:',Tpath
  print,'Fusion method:', Methods[method-1]
  print,'Min value:', DN_min
  print,'Max value:', DN_max

  Tpathflag=intarr(Checknum+1)
  iflag=0
  for iflag=0,Checknum do begin
    if Tpath[iflag] ne '' then Tpathflag[iflag]=1
  endfor

  pairnum=total(Tpathflag);-1
  pairflag=where(Tpathflag eq 1)
  
  
  ENVI, /RESTORE_BASE_SAVE_FILES

  ENVI_BATCH_INIT
  
  if pairnum eq 1 and method eq 2 then begin
  Result = DIALOG_MESSAGE( 'ESTARFM requires at least two paired image input, please add one more paired image input',/ERROR ,title='Fusion Error')
  return
  endif 
  
  if pairnum ge 2 and method ne 2 then begin
    Result = DIALOG_MESSAGE( 'Selected fusion method requires only one paired image input, please remove additional ones',/ERROR ,title='Fusion Error')
    return
  endif
  
  temp_file=Opath+'temp'
  print,'temp_file:',temp_file
  print,'begin:'


;checking geo project information 
 geocheck=1
 for i=0, pairnum-1 do begin
   envi_open_file, Tpath[pairflag[i]], r_fid=fid
   envi_file_query,fid,ns=ns,nl=nl,nb=nb,dims=dims
   map_info=envi_get_map_info(fid=fid,UNDEFINED=UNDEFINED)
   if UNDEFINED eq 1 then print, Tpath[pairflag[i]]+' has no geo projection information)'
   geocheck=geocheck*(1-UNDEFINED)
 endfor
 
if geocheck eq 1 then begin
  print, 'All images have geo projection information. Start cutting images to:'+Opath+'Cut_images'
  CutImages, Tpath[pairflag], Mpath, Opath, out_high_res_path=out_Tpath, out_coarse_res_paths=out_Mpath
  Tpath[pairflag]=out_Tpath
  Mpath=out_Mpath
endif
  
if geocheck eq 0 then begin
  print, 'Some images have no geo projection information.'
  print, 'The program will still run, But ensure  that the ratio of the number of rows and columns between the coarse and high-resolution images is an integer.'
endif  
  
  if pairnum eq 1 then begin
     Mflag=where(Tpathflag eq 0,M_num)
     if M_num eq 0 then begin
      print, 'No coarse images require downscale'
      return
     endif
     

     
     Mpath_team=Mpath[Mflag]
     for iM=0,M_num-1 do begin
       M_predict=Mpath_team[iM]
       Output_file=Opath+file_basename(M_predict)+'_'+Methods[method-1]+'.dat'
       Tpair=Tpath[pairflag]
       Mpair=Mpath[pairflag]
       case methods[method-1] of
        'STARFM': result=STARFM_fileinput(Tpair,Mpair,M_predict, num_class, winsize, Output_file, temp_file,DN_min=float(DN_min),DN_max=float(DN_max))
        'FSDAF': result=FSDAF_fileinput(Tpair,Mpair,M_predict, Output_file, temp_file, num_class=fix(num_class), $
          winsize=fix(winsize), similar_pixel_number=fix(similar_pixel_number),DN_min=float(DN_min), DN_max=float(DN_max))
        'Fit-FC': result=FitFC_fileinput(Tpair,Mpair,M_predict, Output_file, temp_file, winsize=winsize,similar_pixel_number=similar_pixel_number)
       endcase 
     endfor
       
  endif
  
  if pairnum eq 2 then begin
   Mflag=where(Tpathflag eq 0,M_num)
     if M_num eq 0 then begin
      print, 'No coarse images require downscale'
      return
     endif
     Mpath_team=Mpath[Mflag]
     for iM=0,M_num-1 do begin
       M_predict=Mpath_team[iM]
       Output_file=Opath+file_basename(M_predict)+'_'+Methods[method-1]+'.dat'
       Tpair1=Tpath[pairflag[0]]
       Mpair1=Mpath[pairflag[0]]
       Tpair2=Tpath[pairflag[1]]
       Mpair2=Mpath[pairflag[1]]
       result= ESTARFM_FAST(Tpair1,Tpair2,Mpair1,Mpair2,M_predict, Output_file, temp_file, num_class=fix(num_class), $
        winsize=fix(winsize), similar_pixel_number=fix(similar_pixel_number),DN_min=float(DN_min), DN_max=float(DN_max))

     endfor
  endif
  
  print,'finished!'

END





PRO SpatiotemporalBlending, event
  COMPILE_OPT IDL2

  Mpath=strarr(100)
  Tpath=strarr(100)
  Method=0
  Output=''


  ;Creat top level base
  tlb=widget_base(column=2, mbar=mbar,title='Blending Tools', tlb_frame_attr=1)

  ;Creat base to hold everything except buttons
  mainer=widget_base(tlb,column=1,frame=1)

  ;Creat MODIS Image file widgets
  buttsize=200
  Ifbase=widget_base(mainer,row=1,/base_align_center)
  button1=widget_button(Ifbase,value='Import Coarse Images',xsize=buttsize,event_pro='Input_Mfile')
  label1=widget_label(Ifbase,value='                           ')
  button2=widget_button(Ifbase,value='Add Fine image',xsize=buttsize,event_pro='Input_Tfile')


  ;Creat MODIS and TM List
  Lfbase=widget_base(mainer,row=1,/base_align_center)
  Tfilename=['']
  List_M=widget_list(Lfbase,xsize=50,ysize=20)
  List_T=widget_list(Lfbase,xsize=50,ysize=20)

  ;Creat File operation button
  FObase=widget_base(mainer,row=1)
  
  button4=widget_button(FObase,value='Delete',xsize=110, event_pro='Input_MDeletet')
  label=widget_label(FObase,value='                                        ')
  button4=widget_button(FObase,value='Delete',xsize=110, event_pro='Input_TDeletet')

  ;Creat Method selecting button
  MsLbase=widget_base(mainer,row=1)
  label=widget_label(MsLbase,value='Fusion method: ')
  Msbase=widget_base(MsLbase,row=1,/exclusive)
  buttop1=widget_button(Msbase,value='STARFM',SENSITIVE =1, event_pro='Input_STARFM')
  buttop2=widget_button(Msbase,value='ESTARFM',SENSITIVE =1, event_pro='Input_ESTARFM')
  buttop3=widget_button(Msbase,value='FSDAF',SENSITIVE =1, event_pro='Input_FSDAF')
  buttop4=widget_button(Msbase,value='Fit-FC',SENSITIVE =1, event_pro='Input_FitFC')
  ;Creat Parameter input widgets
  Pbase=widget_base(mainer,row=4,/base_align_center)
  label=widget_label(Pbase,value='Number of Classes:')
  Cnum=widget_text(Pbase,/editable,xsize=8,SENSITIVE=0)
  label=widget_label(Pbase,value='Number of Similar pixels:')
  Similar_pixel_num=widget_text(Pbase,/editable,xsize=8,SENSITIVE=0)
  label=widget_label(Pbase,value='Window size(half width):')
  SearchWindow=widget_text(Pbase,/editable,xsize=8)
  DNbase=widget_base(Pbase,column=4,/base_align_center)
  label=widget_label(DNbase,value='Min value: ')
  DN_min=widget_text(DNbase,/editable,xsize=8)
  label=widget_label(DNbase,value='Max value: ')
  DN_max=widget_text(DNbase,/editable,xsize=8)
  

  ;Creat output Directory
  Odbase=widget_base(mainer,row=1,/base_align_center)
  label=widget_label(Odbase,value='Output Directory:')
  Output_path=widget_text(Odbase,/editable,xsize=50)
  button6=widget_button(Odbase,value='Browse...', event_pro='Input_output')

  ;Creat run button
  Rbase=widget_base(mainer,row=1)
  button7=widget_button(Rbase,xsize=75, value='Run', event_pro='Input_run')

  label3=''
  List=0L
  Method=1
  
  info={List_M:List_M,List_T:List_T,Mpath:Mpath,Tpath:Tpath,$
    Output:output, Output_path:Output_path,Method:Method,$
  Cnum:Cnum,Similar_pixel_num:Similar_pixel_num, Searchwindow:Searchwindow,DN_min:DN_min,DN_max:DN_max}
  infoptr = ptr_new(info)

  wxy= get_screen_size()
  xy = widget_info(tlb,/geo)
  offsetxy = (wxy-[xy.SCR_XSIZE,xy.SCR_YSIZE])/2
  widget_control, tlb,xoffset=offsetxy[0],yoffset=offsetxy[1] ;put the topbase into the mid of window
  widget_control,tlb,/realize
  widget_control,tlb,set_uvalue=infoptr
  

 ; realize the topbase

 ; XMANAGER, 'GUI_pro', Topbase  ;monitor the events

  XManager, 'Input', tlb, /NO_BLOCK
END



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;Main GUI END;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

