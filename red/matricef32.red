Red [
]

#system [
    #include %../lib/opencv5.reds
    #include %../lib/cv-mat-types.reds
]

print ["OS: " OS: system/platform]
print ["Red version: " system/version]

create-matrices: routine [
	return: [integer!]
    /local
    m32 	[byte-ptr!]
    w h 	[integer!]
    y x		[integer!]
    idx		[integer!]
    value	[float!]
    
][
	
	w: 320
    h: 240
    print ["Opencv version: " cv5_version lf]
    ;--create 32Float matrix
    
    m32: cv5_mat_create w h CV_32FC1
    print ["m32: " cv5_mat_type m32 " must be: " CV_32FC1 lf]
    print ["Width: " cv5_mat_width m32 lf] 
    print ["Height: " cv5_mat_height m32 lf] 
    print ["Channels: " cv5_mat_channels m32 lf]
    print ["Mat empty?: " cv5_mat_empty m32 lf];--0 matrix is empty   
    
    ;--read matrix
    y: 0
	while [y < h] [
    	x: 0
    	while [x < w] [
        	idx: y * w + x
        	value: cv5_mat_f32_at m32 idx
        	;print ["(" x "," y ") = " value lf]
        	x: x + 1
   	 	]
    	y: y + 1
	]
    
    ;--free matrix 
    cv5_mat_free m32
    1
]

print ["Routine returned: " create-matrices lf]

