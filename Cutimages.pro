PRO CutImages, high_res_paths, coarse_res_paths, Opath, out_high_res_paths=out_high_res_paths, out_coarse_res_paths=out_coarse_res_paths

  ; Initialize output arrays
  file_mkdir,Opath+'Cut_images\'
  out_coarse_res_paths=Opath+'Cut_images\cut_'+file_basename(coarse_res_paths)
  out_high_res_paths=Opath+'Cut_images\cut_'+file_basename(high_res_paths) 
  
  ; Open high-resolution image
  high_res_path=high_res_paths[0]
  envi_open_file, high_res_path, r_fid=high_res_id
  envi_file_query, high_res_id, dims=dims_high, ns=ns_high,nl=nl_high, nb=nb_high
  high_res_map_info = envi_get_map_info(fid=high_res_id)
  high_res_pixel_size = high_res_map_info.ps

  ; Get high-res image dimensions

  ; Loop through each coarse resolution image
  FOR i = 0, N_ELEMENTS(coarse_res_paths) - 1 DO BEGIN
    ; Open coarse-resolution image
    envi_open_file,coarse_res_paths[i],r_fid=coarse_res_id
    envi_file_query, coarse_res_id, dims=dims_coarse, ns=ns_coarse,nl=nl_coarse, nb=nb_coarse
    coarse_res_map_info = envi_get_map_info(fid=coarse_res_id)

    ; Step 1: Ensure projections match
    IF high_res_map_info.proj.PE_COORD_SYS_OBJ  NE coarse_res_map_info.proj.PE_COORD_SYS_OBJ  THEN BEGIN
      print,'Fine and coarse images have different projections, start converting coarse image into projection of fine image'
      convin_path = Opath+'coarse_' + STRTRIM(i, 2) + '_projected'
      envi_convert_file_map_projection, FID=coarse_res_id,pos=indgen(nb_coarse), dims=dims_coarse,o_proj=high_res_map_info.proj, OUT_NAME=convin_path
      ENVI_FILE_MNG,ID=coarse_res_id,/REMOVE
      envi_open_file,convin_path,r_fid=coarse_res_id
      coarse_res_map_info = envi_get_map_info(fid=coarse_res_id)
    ENDIF

    if i eq 0 then begin
    ; Step 2: Calculate resolution ratio
    coarse_res_pixel_size = coarse_res_map_info.ps
    resolution_ratio = max(ROUND(coarse_res_pixel_size / high_res_pixel_size))
    coarse_res_pixel_size2=high_res_pixel_size*resolution_ratio
    
    ; Step 3: Resample the fine image using aggregation
    ns_high2=ns_high/resolution_ratio*resolution_ratio
    nl_high2=nl_high/resolution_ratio*resolution_ratio
    envi_doit, 'resize_doit', fid=high_res_id, pos=indgen(nb_high), dims=[-1,0,ns_high2-1,0,nl_high2-1],interp=3, $
      rfact=[resolution_ratio,resolution_ratio],/In_memory, r_fid=fine_aggregate_id
    fine_aggregate_map_info = envi_get_map_info(fid=fine_aggregate_id)

      
    envi_doit, 'resize_doit', fid=high_res_id, pos=indgen(nb_high), dims=[-1,0,ns_high2-1,0,nl_high2-1],interp=0, $
      rfact=[1,1],out_name=out_high_res_paths[0]
    
    endif
      
        ; Step 3: Resample the coarse image using resize_doit
;envi_file_query, t_fid,  ns=t_ns, nl=t_nl, nb=t_nb
  ; envi_file_query, d_fid, ns=d_ns, nl=d_nl, nb=d_nb
nb = nb_high+nb_coarse
fid = lonarr(nb)
pos = lonarr(nb)
dims = lonarr(5,nb)
for k=0L,nb_high-1 do begin
   fid[k] = fine_aggregate_id
   pos[k] = k
   dims[0,k] = [-1,0,ns_high2/resolution_ratio-1,0,nl_high2/resolution_ratio-1]
endfor
for k=nb_high,nb-1 do begin
  fid[k] = coarse_res_id
  pos[k] = k-nb_high
  dims[0,k] = [-1,0,ns_coarse-1,0,nl_coarse-1]
endfor

out_proj = envi_get_projection(fid=fine_aggregate_id)

out_dt = 4

envi_doit, 'envi_layer_stacking_doit', fid=fid, pos=pos, dims=dims, /EXCLUSIVE,$
   out_dt=out_dt,/IN_MEMORY, interp=1, out_ps=coarse_res_pixel_size2, out_proj=out_proj, r_fid=r_fid

coarse_data=fltarr(ns_high2/resolution_ratio,nl_high2/resolution_ratio,nb_coarse)
for kk=0,nb_coarse-1 do begin   
coarse_data [*,*,kk] = envi_get_data(FID=r_fid, POS=nb_coarse+kk,dims=[-1,0,ns_high2/resolution_ratio-1,0,nl_high2/resolution_ratio-1])
endfor

ENVI_WRITE_ENVI_FIle, coarse_data,out_name=out_coarse_res_paths[i],map_info=fine_aggregate_map_info
ENVI_FILE_MNG,ID=coarse_res_id,/REMOVE
ENVI_FILE_MNG,ID=r_fid,/REMOVE

  ENDFOR
  ; Cleanup

if n_elements(high_res_paths) ge 2 then begin
   for j=1, n_elements(high_res_paths)-1 do begin
  envi_open_file, high_res_paths[j], r_fid=high_res_id2
  envi_doit, 'resize_doit', fid=high_res_id2, pos=indgen(nb_high), dims=[-1,0,ns_high2-1,0,nl_high2-1],interp=0, $
    rfact=[1,1],out_name=out_high_res_paths[j]
  ENVI_FILE_MNG,ID=high_res_id2,/REMOVE
  endfor
  
endif
  ENVI_FILE_MNG,ID=high_res_id,/REMOVE
  ENVI_FILE_MNG,ID=fine_aggregate_id,/REMOVE


END