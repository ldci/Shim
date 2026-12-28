Red/System []

#include %../lib/opencv5.reds
#include %../lib/cv-image-flags.reds

main: func [
    /local
        w [integer!]
        h [integer!]
        x [integer!]
        y [integer!]
        v [integer!]
        n1 [integer!]
        n2 [integer!]
        rgb [byte-ptr!]
        p [byte-ptr!]
        m [byte-ptr!]
        gray [byte-ptr!]
        smooth [byte-ptr!]
        edges [byte-ptr!]
        m2 [byte-ptr!]
        cap [byte-ptr!]
        frame [byte-ptr!]
        status [integer!]
        read-status [integer!]
		width [integer!]
		height [integer!]
		channels [integer!]
][
	w: 320
    h: 240

    print ["opencv version: " cv5_version lf]
    
    rgb: allocate (w * h * 3)
    if rgb = null [fail "allocate RGB buffer"]
    
    ; Crée un damier de pixels gris en RGB.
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
    
    m: cv5_mat_new
    gray: cv5_mat_new
    smooth: cv5_mat_new
    edges: cv5_mat_new

    if m = null [fail "mat_new"]
    if gray = null [fail "mat_new"]
    if smooth = null [fail "mat_new"]
    if edges = null [fail "mat_new"]
    status: cv5_mat_from_rgb m rgb w h
    if status = 0 [fail "mat_from_rgb"]
	status: cv5_cvt_color m gray 6
	print ["cv5_cvt_color test: " status lf]
	if status = 0 [fail "cvt_color BGR2GRAY"]
	
	status: cv5_gaussian_blur gray smooth 5 5 0.0 0.0
	print ["cv5_gaussian_blur test: " status lf]
	if status = 0 [fail "gaussian_blur"]
	
	status: cv5_canny smooth edges 50.0 150.0
	print ["cv5_canny smooth test: " status lf]
	if status = 0 [fail "canny"]
	
	n1: cv5_count_nonzero edges
    print [
        "canny nonzero test: " n1
        " (" cv5_mat_width edges "x" cv5_mat_height edges ")" lf
    ]
    if n1 <= 0 [fail "no edges detected"]
        
    status: cv5_imwrite
    "/Users/fjouen/Programmation/Red_ARM/code/shim/red_System/builds/shim-canny.png"
    edges
	print ["cv5_imwrite test: " status lf]
	if status = 0 [fail "imwrite"]
    
	m2: cv5_imread
    "/Users/fjouen/Programmation/Red_ARM/code/shim/red_System/builds/shim-canny.png" IMREAD_GRAYSCALE
        ;0 ;--grayscale (IMREAD_GRAYSCALE)
    print ["cv5_imread test: " status lf]
    if m2 = null [fail "imread"]
    
    n2: cv5_count_nonzero m2
    print ["png roundtrip nonzero: " n2 lf]

	cap: cv5_cap_open 0
	either cap = null [
    	print ["camera 0: absent" lf]
	][
    	print ["camera 0: present" lf]
    	frame: cv5_mat_new
        if frame = null [fail "camera frame mat_new"]
        status: cv5_cap_read cap frame
        if status <> 0 [
            print [
                "frame: "
                cv5_mat_width frame "x" cv5_mat_height frame
                " ch=" cv5_mat_channels frame lf
            ]
        ]
        if status = 0 [print ["frame read failed: " cv5_last_error lf]]
		cv5_mat_free frame
        cv5_cap_free cap
	]
	cv5_mat_free m
    cv5_mat_free gray
    cv5_mat_free smooth
    cv5_mat_free edges
    cv5_mat_free m2
    free rgb

    print ["SHIM TEST PASS" lf]
    quit 0
]	;--end of main

main