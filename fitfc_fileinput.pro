Function FitFC_fileinput,Tpair,Mpair,M_predict, Output_file, temp_file, winsize=winsize,similar_pixel_number=similar_pixel_number
 COMPILE_OPT IDL2
  print,'running Fit-FC for '+M_predict
    t0=systime(1)                  ;the initial time of program running

  
  win=winsize[0]
  winS=1                       ;regression: set the half window size
  num=similar_pixel_number[0]
  ;------------------------------------------------------------------------
  ;open the coarse image of the first pair
  FileName1 = Mpair
  GetData,ImgData=coarse1,FileName = FileName1,Fid=fid1
  envi_file_query,fid1,ns=ns_coarse,nl=nl_coarse,nb=nb,dims=dims

  ;open the coarse image of the second pair
  FileName2 = M_predict
  GetData,ImgData=coarse2,FileName = FileName2,Fid=fid2

  ;open the fine img
  FileName3 = Tpair
  GetData,ImgData=fine,FileName = FileName3, Fid=fid3
  envi_file_query,fid3,ns=ns_fine,nl=nl_fine,dims=dims

  ratio = (ns_fine*1.0)/ns_coarse

  
  num = min([floor(ratio*1.5), 40])         ;set number of similar pixels

  residuals = fltarr(ns_coarse, nl_coarse, nb)
  finePre1 = fltarr(ns_fine, nl_fine, nb)
  finePre2 = fltarr(ns_fine, nl_fine, nb)
  for m = 0, nb-1 do begin
    ;Regression model
    for i = 0, ns_coarse-1 do begin
      for j = 0, nl_coarse-1 do begin
        ai=max([0,i-winS])                         ; the MODIS window location
        bi=min([ns_coarse-1,i+winS])               ; 预设的窗口大小为3*3，w取值为1
        aj=max([0,j-winS])
        bj=min([nl_coarse-1,j+winS])

        n_N = (bi-ai+1) * (bj-aj+1)
        X = reform(coarse1[ai:bi, aj:bj, m], n_N)*1.0
        Y = reform(coarse2[ai:bi, aj:bj, m], n_N)*1.0

        result = regress(X,Y,const=const,CORRELATION=cor)
        if ~finite(cor) then begin
          for ii=1, 10 do begin
            winSt = winS + ii
            ai=max([0,i-winSt])                         
            bi=min([ns_coarse-1,i+winSt])               
            aj=max([0,j-winSt])
            bj=min([nl_coarse-1,j+winSt])

            n_N = (bi-ai+1) * (bj-aj+1)
            X = reform(coarse1[ai:bi, aj:bj, m], n_N)*1.0
            Y = reform(coarse2[ai:bi, aj:bj, m], n_N)*1.0
            result = regress(X,Y,const=const,CORRELATION=cor)
            if finite(cor) then begin
              break;
            endif
          endfor
        endif
        
        residuals[i,j,m] = coarse2[i,j,m]-(result[*]*coarse1[i,j,m]+const)
        finePre1[i*ratio:(i+1)*ratio-1, j*ratio:(j+1)*ratio-1, m] = result[0]*fine[i*ratio:(i+1)*ratio-1, j*ratio:(j+1)*ratio-1,m]+const

      endfor
    endfor
  endfor

  residuals = congrid(residuals, ns_fine,nl_fine,nb, cubic=0)

  ;compute the distance of each pixel in the window with the target pixel (integrate window)
  D_D_all=((win-indgen(win*2+1)#(intarr(1,win*2+1)+1))^2+(win-(intarr(win*2+1)+1)#indgen(1,win*2+1))^2)^0.5
  D_D_all=reform(D_D_all,(win*2+1)*(win*2+1))

  for i = 0, ns_fine-1 do begin
    for j = 0, nl_fine-1 do begin
      ai=max([0,i-win])                         ; the MODIS window location
      bi=min([ns_fine-1,i+win])               ; 预设的窗口大小为3*3，w取值为1
      aj=max([0,j-win])
      bj=min([nl_fine-1,j+win])

      col_wind=indgen(bi-ai+1)#(intarr(1,bj-aj+1)+1)*1.0
      row_wind=(intarr(bi-ai+1)+1)#indgen(1,bj-aj+1)*1.0

      n_N = (bi-ai+1)*(bj-aj+1)
      ci=i-ai      ;location of target pixel
      cj=j-aj
      tmp =reform(fine[ai:bi, aj:bj, *], n_N, nb)*1.0
      S = fltarr((bi-ai+1), (bj-aj+1))
      for m = 0, nb-1 do begin
        S = S+(tmp[*,m]-fine[i,j,m])^2
      endfor
      S = sqrt(S/nb)
      Ind = sort(S)
      Ind = Ind[0:num-1]
      ;D = mean((tmp-reform(fine[i,j,*],nb_fine))^2,DIMENSION=0)

      col_wind=indgen(bi-ai+1)#(intarr(1,bj-aj+1)+1)*1.0
      row_wind=(intarr(bi-ai+1)+1)#indgen(1,bj-aj+1)*1.0

      if ((bi-ai+1)*(bj-aj+1) lt (win*2.0+1)*(win*2.0+1)) then begin   ;not an integrate window
        D_D_cand=((ci-col_wind)^2+(cj-row_wind)^2)^0.5
      endif else begin
        D_D_cand=D_D_all      ;integrate window
      endelse

      D_D_cand=(1.0+D_D_cand/win)
      D_D_cand = D_D_cand[Ind]
      C_D=1.0/D_D_cand
      weight = C_D/total(C_D)

      for m = 0, nb-1 do begin
        finePre2[i,j,m] = total((finePre1[ai:bi, aj:bj, m] + residuals[ai:bi, aj:bj, m])[ind]*weight)
      endfor
    endfor
  endfor


  map_info = envi_get_map_info(fid = fid3)
  OutName1 = Output_file
  Envi_Write_Envi_File, finePre2, Out_Name = OutName1, r_fid=fid_temp1, ns = ns_fine, nl = nl_fine, nb = nb_fine, MAP_INFO=map_info

 print,'finished: '+ Output_file, ' time cost ', systime(1)-t0,'s' 
  return,1

  
END