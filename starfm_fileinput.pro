Function STARFM_fileinput,Tpair,Mpair,M_predict, num_class, winsize, Output_file, temp_file,DN_min=DN_min,DN_max=DN_max
  print,'running STARFM for '+M_predict
  t0=systime(1)                  ;the initial time of program running
  
  win=winsize[0]                              ;set the haif window size，25表示窗口大小为25*25
  num_class=num_class[0]
  DN_min=DN_min[0]                         ;set the range of DN value of the image,If byte, 0 and 255
  DN_max=DN_max[0]
  uncertainL=0.005*DN_max
  uncertainM=0.005*DN_max
  ;file_mkdir,temp_file                    ;set the temporary file location
  S_uncer=(uncertainL^2+uncertainM^2)^0.5                          ;表示M与L的反射率差值
  T_uncer=(uncertainM^2+uncertainM^2)^0.5                          ;表示M与M的反射率差值
  combine_uncer=(S_uncer^2+T_uncer^2)^0.5
  ;------------------------------------------------------------------------

  ;set number of similar pixels
  ;------------------------------------------------------------------------
  ;open the first coarse NDVI
  GetData,ImgData=coarse1,FileName = Mpair, Fid=fid1
  envi_file_query,fid1,ns=nsc,nl=nlc,nb=nbc,dims=dims_coarse
  map_infoC= envi_get_map_info(fid = fid1)

  ;open the second coarse NDVI
  GetData,ImgData=coarse2,FileName = M_predict, Fid=fid2

  ;open the fine img
  GetData,ImgData=fine,FileName = Tpair, Fid=fid3
  envi_file_query,fid3,ns=ns,nl=nl,nb=nb,dims=dims_fine
  map_infoF= envi_get_map_info(fid = fid3)
  
  finePre = fltarr(ns, nl, nb)
  ;DFusion = fine + congrid(coarse2,ns,nl,nb, /CENTER) - congrid(coarse1,ns,nl,nb, /CENTER)
  DFusion = fine + rebin(coarse2-coarse1,ns,nl,nb, /sample); - congrid(coarse1,ns,nl,nb, /CENTER)
  ;T_D_image=congrid(coarse2,ns,nl,nb) - congrid(coarse1,ns,nl,nb)
  S_D_image=abs(fine-rebin(coarse1,ns,nl,nb,/sample))
  S_D_image2_uncertain=S_D_image+combine_uncer

  ;compute the distance of each pixel in the window with the target pixel (integrate window)
  D_D_all=((win-indgen(win*2+1)#(intarr(1,win*2+1)+1))^2+(win-(intarr(win*2+1)+1)#indgen(1,win*2+1))^2)^0.5
  D_D_all=1.0+D_D_all/win
  ;D_D_all=reform(D_D_all,(win*2+1)*(win*2+1))
  ;similar_th=fltarr(nb)            ;compute the threshold of similar pixel seeking
  
  for iband=0,nb-1 do begin
    fineband=fine[*,*,iband]
    similar_th=stddev(fineband)*2.0/(num_class+0.5)     ;每一个波段上都有对应的阈值
    total_similar=fltarr(ns,nl)
    finePreband=fltarr(ns,nl)
    Dfusionband=Dfusion[*,*,iband]
    S_D_image_band=S_D_image[*,*,iband]
    S_D_image2_uncertain_band=S_D_image2_uncertain[*,*,iband]
    for i=-win,win do begin
    for j=-win,win do begin
      S_similar=abs(fineband-shift(fineband,i,j))
      S_D_band=shift(S_D_image_band,i,j)
      similar_mask1=(S_similar le similar_th) and (S_D_band lt S_D_image2_uncertain_band)
      similar_mask2= S_similar lt combine_uncer                        ;相似性小于不确定性，权重为1
      ;T_similar=abs(shift(T_D_image[*,*,iband],i,j))                  ;时间相似性，Modis已知时期与Modis位置时期相减(单pair无需时间相似性)
      composit_similar=similar_mask1*1.0/((1.0+S_D_band)*D_D_all[i+win,j+win])+similar_mask2*1.0   ; 相似性与窗口的乘积
      total_similar=composit_similar+total_similar
      finePreband=finePreband+composit_similar*shift(Dfusionband,i,j)
      ;print, systime(1)-t0,'s'
    endfor
    endfor
    
    finePre[*,*,iband]=finePreband/total_similar
  
  endfor
 
 
  Envi_Write_Envi_File, finePre, Out_Name = Output_file, r_fid=fid_temp1, ns = ns_fine, nl = nl_fine, nb = nb_fine, MAP_INFO=map_infoF


  print,'finished: '+ Output_file, ' time cost ', systime(1)-t0,'s'
  return,1
END