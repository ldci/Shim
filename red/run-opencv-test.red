Red []

#system [
    #include %../lib/opencv5.reds
    #include %../lib/cv-mat-types.reds
    #include %../lib/cv-image-flags.reds
    #include %../lib/cv-color-conversion.reds
]


run-opencv-test: routine [
    return: [integer!]
    /local
        w [integer!]
        h [integer!]
        x [integer!]
        y [integer!]
        v [integer!]
        n1 [integer!]
        n2 [integer!]
        p [byte-ptr!]
        rgb [byte-ptr!]
        m [byte-ptr!]
        gray [byte-ptr!]
        smooth [byte-ptr!]
        edges [byte-ptr!]
        m32	[byte-ptr!]
        m2 [byte-ptr!]
        dst [byte-ptr!]
        cap [byte-ptr!]
        frame [byte-ptr!]
        out1 [float-ptr!]
        out4 [float-ptr!]
        out6 [float-ptr!]
        vals2 [float-ptr!]	;--double* vals2 in c++ code
        locs4 [int-ptr!]
        vals-buf [byte-ptr!]
        locs-buf [byte-ptr!]
        out1-buf [byte-ptr!]
        out4-buf [byte-ptr!]
        out6-buf [byte-ptr!]
        value [float!]
        ret	  [byte-ptr!]
        cset [byte-ptr!]
        xy [int-ptr!]
        xywh4 [int-ptr!]
        status [integer!]
        idx [integer!]
][
    w: 320
    h: 240

    print ["opencv version: " cv5_version lf]
	;--memory allocation for pointers
	print ["Memory allocation" lf]
    rgb: allocate (w * h * 3)
    if rgb = null [fail "allocate RGB buffer"]
    
    vals-buf: allocate 16
	locs-buf: allocate 16
	vals2: as float-ptr! vals-buf
	locs4: as int-ptr! locs-buf
	if any [vals-buf = null locs-buf = null] [fail "allocate min/max buffers"]
	
	out1-buf: allocate 8
	out4-buf: allocate 32
	out6-buf: allocate 48
	if any [out1-buf = null out4-buf = null out6-buf = null] [
    fail "allocate output buffers"]
    out1: as float-ptr! out1-buf
	out4: as float-ptr! out4-buf
	out6: as float-ptr! out6-buf
	

    ; Crée un damier gris en RGB.
    p: rgb
    y: 0
    while [y < h] [
        x: 0
        while [x < w] [
            v: 32
            if ((((x >> 5) + (y >> 5)) and 1) <> 0) [v: 255]

            p/1: as byte! v
            p: p + 1
            p/1: as byte! v
            p: p + 1
            p/1: as byte! v
            p: p + 1

            x: x + 1
        ]
        y: y + 1
    ]
	print ["Done" lf]
	
	; --- Mat --------------------------------------------------------
	print ["******************************" lf]
	print ["Matrix tests" lf]
    m: cv5_mat_new
    gray: cv5_mat_new
    smooth: cv5_mat_new
    edges: cv5_mat_new
    dst: cv5_mat_new
    m32: cv5_mat_new

    if m = null [fail "mat_new"]
    if gray = null [fail "mat_new"]
    if smooth = null [fail "mat_new"]
    if edges = null [fail "mat_new"]
    if dst = null [fail "mat_new"]
    if m32 = null [fail "mat_new"]

    status: cv5_mat_from_rgb m rgb w h
    if status = 0 [fail "cv5_mat_from_rgb"]
    
    status: cv5_mat_dims m 
    print ["cv5_mat_dims test: " status lf]
    if status = 0 [fail "cv5_mat_dims"]    
    
    status: cv5_mat_dim m 0
    print ["cv5_mat_dim 0 test: " status lf] 	;--returns height (h)
    
    status: cv5_mat_dim m 1
    print ["cv5_mat_dim 1 test: " status lf]	;--returns width (w)
    if status = 0 [fail "cv5_mat_dim"] 
    
    status: cv5_mat_total m
    print ["cv5_mat_total test: " status lf]
    if status = 0 [fail "cv5_mat_total"] 		;--returns 320x240
   
   	;--A Revoir returns a float value
   	m32: cv5_mat_create w h CV_32FC1
   	m32/value: as-byte! 1
    value: cv5_mat_f32_at m32 1
    print ["cv5_mat_f32_at test: " m32 value lf]
    print ["m32/value: " m32/value lf]
    if value = 0.0 [fail "cv5_mat_f32_at"]
    
	; --- Image processing ------------------------------------------
	print ["******************************" lf]
	print ["Image processing tests" lf]
    status: cv5_cvt_color m gray COLOR_BGR2GRAY ;6
    print ["cv5_cvt_color test: " status lf]
    if status = 0 [fail "cvt_color BGR2GRAY"]

    status: cv5_gaussian_blur gray smooth 5 5 0.0 0.0
    print ["cv5_gaussian_blur test: " status lf]
    if status = 0 [fail "gaussian_blur"]

    status: cv5_canny smooth edges 50.0 150.0
    print ["cv5_canny test: " status lf]
    if status = 0 [fail "canny"]
    
    status: cv5_resize m m 320 240 1
	print ["cv5_resize test: " status lf]
    if status = 0 [fail "cv5_resize"]
    
    status: cv5_flip m m 1
    print ["cv5_flip test: " status lf]
    if status = 0 [fail "cv5_flip"]
    
    n1: cv5_count_nonzero edges
    print [
        "canny nonzero test: " n1
        " (" cv5_mat_width edges "x" cv5_mat_height edges ")" lf
    ]
    if n1 <= 0 [fail "no edges detected"]
    
    status:  cv5_threshold m m 5.0 127.0 1 out1 
    print ["cv5_threshold: " status lf]
    if status = 0 [fail "cv5_threshold"]
    
    status: cv5_median_blur m m 5
    print ["cv5_median_blur: " status lf]
    if status = 0 [fail "cv5_median_blur"]
    
    status: cv5_sobel gray dst 1 0 3
    print ["cv5_sobel: " status lf]
    if status = 0 [fail "cv5_sobel"]
    
    status: cv5_laplacian m m 3
    print ["cv5_laplacian: " status lf]
    if status = 0 [fail "cv5_laplacian"]
    
    status: cv5_equalize_hist gray dst
    print ["cv5_equalize_hist: " status lf]
    if status = 0 [fail "cv5_equalize_hist"]
    
    status: cv5_morphology m m 1 1 1 1 1 3
    print ["cv5_morphology: " status lf]
    if status = 0 [fail "cv5_morphology"]

	status: cv5_absdiff m m dst 
	print ["cv5_absdiff: " status lf]
    if status = 0 [fail "cv5_absdiff"]
    
    status: cv5_add_weighted m 1.0 m 0.5 0.5 dst 
    print ["cv5_add_weighted: " status lf]
    if status = 0 [fail "cv5_add_weighted "]
    
	status: cv5_mean m out4
	print ["cv5_mean: " status lf]
    if status = 0 [fail "cv5_mean"]
    
	status: cv5_rotation_matrix 0.5 0.5 30.0 1.0 out6 
	print ["cv5_rotation_matrix: " status lf]
    if status = 0 [fail "cv5_rotation_matrix"]
    
    status: cv5_warp_affine m dst out6 w h 1
    print ["cv5_warp_affine: " status lf]
    if status = 0 [fail "cv5_warp_affine"]
    
    status: cv5_match_template m m dst 1
    print ["cv5_match_template: " status lf]
    if status = 0 [fail "cv5_match_template"]
	
    status: cv5_min_max_loc gray vals2 locs4
    print ["cv5_min_max_loc: " status lf]
    if status = 0 [fail "cv5_min_max_loc"]
    free vals-buf
	free locs-buf
	
	; --- Contours ---------------------------------------------------
	print ["******************************" lf]
	;--for binary images
	print ["Contours tests" lf]
	gray: cv5_imread
    "/Users/fjouen/Programmation/Red_ARM/code/shim/red_System/diamond.png" IMREAD_GRAYSCALE
    print ["cv5_imread test: " gray lf]
	ret: cv5_find_contours gray 1 1
	print ["cv5_find_contours:" ret lf]
	if ret = null [fail "cv5_find_contours"]
	
    
	; --- Image codecs -----------------------------------------------
	print ["******************************" lf]
	print ["Image codecs tests" lf]
    status: cv5_imwrite
        "/Users/fjouen/Programmation/Red_ARM/code/shim/red_System/builds/shim-canny.png"
        edges
    print ["cv5_imwrite test: " status lf]
    if status = 0 [fail "imwrite"]

    m2: cv5_imread
    "/Users/fjouen/Programmation/Red_ARM/code/shim/red_System/builds/shim-canny.png" IMREAD_GRAYSCALE
    ;print ["cv5_imread test: " m2 lf]
    status: 0
	if m2 <> null [status: 1]
    if m2 = null [fail "imread"]
    print ["cv5_imread test: " status " (" m2 ")"lf]

    n2: cv5_count_nonzero m2
    print ["png roundtrip nonzero: " n2 lf]

	; --- Video capture ---------------------------------------------
	print ["******************************" lf]
	print ["Video capture tests" lf]
    cap: cv5_cap_open 0
    either cap = null [
        print ["camera 0: absent" lf]
    ][
        print ["camera 0: present" lf]
        frame: cv5_mat_new
        if frame = null [fail "camera frame mat_new"]

        status: cv5_cap_read cap frame
        either status <> 0 [
            print [
                "reading frame: "
                cv5_mat_width frame "x" cv5_mat_height frame
                " ch=" cv5_mat_channels frame lf
            ]
        ][
            print ["frame read failed: " cv5_last_error lf]
        ]

        cv5_mat_free frame
        cv5_cap_free cap
    ]
    print ["******************************" lf]
	print ["releasing matrices" lf]
    cv5_mat_free m
    cv5_mat_free gray
    cv5_mat_free smooth
    cv5_mat_free edges
    cv5_mat_free m2
    cv5_mat_free dst
    cv5_mat_free m32
    free rgb
    free out1-buf
    free out4-buf
    free out6-buf
    free vals-buf
    free locs-buf
	print ["******************************" lf]
    print ["SHIM TEST PASS" lf]
    print ["******************************" lf]
    1
]



;

result: run-opencv-test
print ["Routine returned: " result lf]