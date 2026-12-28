Red/System []

#import [
    "/usr/local/lib/libopencv5c.dylib" cdecl [
        cv5_version: "cv5_version" [
            return: [c-string!]
        ]
        cv5_last_error: "cv5_last_error" [
            return: [c-string!]
        ]

        cv5_mat_new: "cv5_mat_new" [
            return: [byte-ptr!]
        ]
        cv5_mat_free: "cv5_mat_free" [
            mat [byte-ptr!]
        ]
        cv5_mat_from_rgb: "cv5_mat_from_rgb" [
            mat [byte-ptr!]
            rgb [byte-ptr!]
            width [integer!]
            height [integer!]
            return: [integer!]
        ]
        cv5_cvt_color: "cv5_cvt_color" [
            src [byte-ptr!]
            dst [byte-ptr!]
            code [integer!]
            return: [integer!]
        ]
        cv5_gaussian_blur: "cv5_gaussian_blur" [
            src [byte-ptr!]
            dst [byte-ptr!]
            kw [integer!]
            kh [integer!]
            sigma-x [float!]
            sigma-y [float!]
            return: [integer!]
        ]
        cv5_canny: "cv5_canny" [
            src [byte-ptr!]
            dst [byte-ptr!]
            threshold1 [float!]
            threshold2 [float!]
            return: [integer!]
        ]
        cv5_count_nonzero: "cv5_count_nonzero" [
            mat [byte-ptr!]
            return: [integer!]
        ]
        cv5_mat_width: "cv5_mat_width" [
            mat [byte-ptr!]
            return: [integer!]
        ]
        cv5_mat_height: "cv5_mat_height" [
            mat [byte-ptr!]
            return: [integer!]
        ]
        cv5_mat_channels: "cv5_mat_channels" [
            mat [byte-ptr!]
            return: [integer!]
        ]

        cv5_imwrite: "cv5_imwrite" [
            filename [c-string!]
            mat [byte-ptr!]
            return: [integer!]
        ]
        cv5_imread: "cv5_imread" [
            filename [c-string!]
            flags [integer!]
            return: [byte-ptr!]
        ]

        cv5_cap_open: "cv5_cap_open" [
            index [integer!]
            return: [byte-ptr!]
        ]
        cv5_cap_read: "cv5_cap_read" [
            cap [byte-ptr!]
            frame [byte-ptr!]
            return: [integer!]
        ]
        cv5_cap_free: "cv5_cap_free" [
            cap [byte-ptr!]
        ]
    ]
]	;--end of import 

fail: func [what [c-string!]] [
    print ["FAIL: " what " | cv5: " cv5_last_error lf]
    quit 1
]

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
            if ((((x >> 5) + (y >> 5)) and 1) <> 0) [
                v: 255
            ]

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
	if status = 0 [fail "cvt_color BGR2GRAY"]
	
	status: cv5_gaussian_blur gray smooth 5 5 0.0 0.0
	if status = 0 [fail "gaussian_blur"]
	
	status: cv5_canny smooth edges 50.0 150.0
	if status = 0 [fail "canny"]
	
	n1: cv5_count_nonzero edges
    print [
        "canny nonzero: " n1
        " (" cv5_mat_width edges "x" cv5_mat_height edges ")" lf
    ]
    if n1 <= 0 [fail "no edges detected"]
    
    ; Chemin adapté à votre Mac.
    
    status: cv5_imwrite
   "/Users/fjouen/Programmation/Red_ARM/code/shim/red_System/builds/shim-canny.png"
    edges

	if status = 0 [
    	fail "imwrite"
	]
    
	 m2: cv5_imread
        "/Users/fjouen/Programmation/Red_ARM/code/shim/red_System/builds/shim-canny.png"
        0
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