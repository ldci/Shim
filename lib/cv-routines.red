Red [
]
#system [
	#include %opencv5.reds
	#include %cv-image-flags.reds
	#include %cv-color-conversion.reds
	#include %cv-mat-types.reds
	#include %cv-contours-flags.reds
	mat: declare byte-ptr!			;--generic matrix
	src: declare byte-ptr!			;--for image processing
	dst: declare byte-ptr!			;--for image processing
	a:	declare byte-ptr!			;--for image processing (cv-abs-diff)
	b:	declare byte-ptr!			;--for image processing (cv-abs-diff)
	templ: declare byte-ptr!		;--for image processing (cv-match-template)
	cset:  declare byte-ptr!		;--for contours detection
	out1: declare float-ptr!		;--for contours detection
	xy: declare	int-ptr!			;--for contours detection
	xy-cap: 0						;--for contours detection
	xy-count: 0						;--for contours detection
	bbox-xywh: declare int-ptr!		;--for contours detection
	bbox-xywh-ready: 0				;--for contours detection
	cap: declare byte-ptr!			;--for video IO
	frame: declare byte-ptr!		;--for video IO
	writer: declare byte-ptr!		;--for video IO
	orb: declare byte-ptr!			;--for ORB keypoints and matching
	kpset: declare byte-ptr! 		;--for ORB keypoints and matching
	out-triples: declare int-ptr! 	;--for ORB keypoints and matching
	net: declare byte-ptr!			;--for DNN
	fd: declare byte-ptr!			;--for YuNet face detector
]

;**************** Matrices **************

cv-width: routine [
    return: [integer!]
][
	either src = null [0][cv5_mat_width src]
]

cv-height: routine [
    return: [integer!]
][
	either src = null [0][cv5_mat_height src]
]

; imread flags for cv-open
;IMREAD_UNCHANGED: -1
;IMREAD_GRAYSCALE: 0
;IMREAD_COLOR: 1
;IMREAD_ANYDEPTH: 2
;IMREAD_ANYCOLOR: 4
;IMREAD_LOAD_GDAL: 8
;IMREAD_REDUCED_GRAYSCALE_2: 16
;IMREAD_REDUCED_COLOR_2: 17
;IMREAD_REDUCED_GRAYSCALE_4: 32
;IMREAD_REDUCED_COLOR_4: 33
;IMREAD_REDUCED_GRAYSCALE_8: 64
;IMREAD_REDUCED_COLOR_8: 65
;IMREAD_IGNORE_ORIENTATION: 128

cv-open: routine [
    path [string!]
    flag [integer!]
    return: [integer!]
    /local cpath [c-string!]
][
    cpath: as c-string! string/rs-head path
    src: cv5_imread cpath flag
    dst: cv5_mat_create cv-width cv-height CV_8UC3
    either any [src = null dst = null] [0][1]
]

cv-close: routine [] [
    unless src = null [
        cv5_mat_free src
        src: null
    ]
    unless dst = null [
        cv5_mat_free dst
        dst: null
    ]
]



;**************** Image Processing **************
cv-color: routine [
	code [integer!]
	return: [integer!]
][
	cv5_cvt_color src dst code
]

cv-gaussian-blur: routine [
	kw [integer!]
    kh [integer!]
    sigma-x [float!]
    sigma-y [float!]
    return: [integer!]
][
	cv5_gaussian_blur src dst kw kh sigma-x sigma-y
]

cv-canny: routine [
    threshold1 [float!]
    threshold2 [float!]
    return: [integer!]
][
	cv5_canny src dst threshold1 threshold2
]

cv-resize: routine [
	width [integer!]
    height [integer!]
    interpolation [integer!]
    return: [integer!]
][
	cv5_resize src dst width height interpolation
]

cv-flip: routine [
	code [integer!]
	return: [integer!]
][
	cv5_flip src dst code
]

cv-count-nonzero: routine [
	return: [integer!]
][
	cv5_count_nonzero src
]

cv-threshold: routine [
	thresh [float!]
	maxval [float!]
    ttype [integer!]
    return: [integer!]
][
	cv5_threshold src dst thresh maxval ttype out1
]

cv-median-blur: routine [
	ksize [integer!]
	return: [integer!]
][
	 cv5_median_blur src dst ksize
]

cv-sobel: routine [
	dx [integer!]
    dy [integer!]
    ksize [integer!]
    return: [integer!]
][
	cv5_sobel src dst dx dy ksize
]

cv-laplacian: routine [
	ksize [integer!]
    return: [integer!]
][
	cv5_laplacian src dst ksize
]

cv5-equalize-hist: routine [
	return: [integer!]
][
	cv5_equalize_hist src dst
]

cv-morphology: routine [
	op [integer!]
    shape [integer!]
    kw [integer!]
    kh [integer!]
    iterations [integer!]
    return: [integer!]
][
	cv5_morphology src dst op shape kw kh iterations
]

cv-absdiff: routine [
	return: [integer!]
][
	cv5_absdiff a b dst
]

cv-add-weighted: routine [
	alpha [float!]
	beta [float!]
    gamma [float!]
    return: [integer!]
][
	cv5_add_weighted a alpha b beta gamma dst
]

cv-mean: routine [ 
	return: [float!]
	/local
	status [integer!]
][
	status: cv5_mean src out1
	;--the float value
	either status = 0 [0.0][out1/value]
]

cv-rotation-matrix: routine [
	cx [float!]
    cy [float!]
    angle [float!]
    scale [float!]
    return: [integer!]
][
	cv5_rotation_matrix cx cy angle scale out1
]

cv-warp-affine: routine [
	width [integer!]
    height [integer!]
    interpolation [integer!]
    return: [integer!]
][
	cv5_warp_affine src dst out1 width height interpolation
]

cv-match-template: routine [
	method [integer!]
    return: [integer!]
][
	cv5_match_template src templ dst method
]

cv-min-max-loc: routine [
	return: [integer!]
	/local vals [float-ptr!] locs [int-ptr!] status [integer!]
][
	vals: as float-ptr! allocate 16   ; 2 float! de 32 bits
    locs: as int-ptr! allocate 16    ; 4 integer! de 32 bits
    status: cv5_min_max_loc src vals locs
    either status = 0 [0] [1]
]

cv-min-value: routine [
    return: [float!]
    /local vals [float-ptr!] locs [int-ptr!] status [integer!]
][
    vals: as float-ptr! allocate 16   ; 2 float! de 32 bits
    locs: as int-ptr! allocate 16    ; 4 integer! de 32 bits
    status: cv5_min_max_loc src vals locs
    either status = 0 [0.0] [vals/1]
]

cv-max-value: routine [
    return: [float!]
    /local vals [float-ptr!] locs [int-ptr!] status [integer!]
][
    vals: as float-ptr! allocate 16   ; 2 float! de 32 bits
    locs: as int-ptr! allocate 16    ; 4 integer! de 32 bits
    status: cv5_min_max_loc src vals locs
    either status = 0 [0.0] [vals/2]
]

cv-min-location-x: routine [
    return: [integer!]
    /local vals [float-ptr!] locs [int-ptr!] status [integer!]
][
    vals: as float-ptr! allocate 16   ; 2 float! de 32 bits
    locs: as int-ptr! allocate 16    ; 4 integer! de 32 bits
    status: cv5_min_max_loc src vals locs
    either status = 0 [0] [locs/1]
]

cv-min-location-y: routine [
    return: [integer!]
    /local vals [float-ptr!] locs [int-ptr!] status [integer!]
][
    vals: as float-ptr! allocate 16   ; 2 float! de 32 bits
    locs: as int-ptr! allocate 16    ; 4 integer! de 32 bits
    status: cv5_min_max_loc src vals locs
    either status = 0 [0] [locs/2]
]

cv-max-location-x: routine [
    return: [integer!]
    /local vals [float-ptr!] locs [int-ptr!] status [integer!]
][
    vals: as float-ptr! allocate 16   ; 2 float! de 32 bits
    locs: as int-ptr! allocate 16    ; 4 integer! de 32 bits

    status: cv5_min_max_loc src vals locs
    either status = 0 [0] [locs/3]
]

cv-max-location-y: routine [
    return: [integer!]
    /local vals [float-ptr!] locs [int-ptr!] status [integer!]
][
    vals: as float-ptr! allocate 16   ; 2 float! de 32 bits
    locs: as int-ptr! allocate 16    ; 4 integer! de 32 bits

    status: cv5_min_max_loc src vals locs
    either status = 0 [0] [locs/4]
]

;**************** Contours **************

get-contours-address: routine [
    mode    [integer!]
    method  [integer!]
    return: [integer!]
    /local cset [byte-ptr!]
][
    cset: cv5_find_contours src mode method
    as integer! cset
]

cv-find-contours: routine [
    mode    [integer!]
    method  [integer!]
    flag 	[integer!] ;--1 src 2 dst
    return: [integer!]  
][
    either flag = 1 
    [cset: cv5_find_contours src mode method]
    [cset: cv5_find_contours dst mode method]
    ; print [size? cset lf] -> 8
    as integer! cset
]

;--cv_contours_size returns the number of contours in image
cv_contours_size: routine [
	return: [integer!]
][
	cv5_contours_size cset
]

;--number of point for each identified contour
cv-contour-npoints: routine [
	idx [integer!]
	return: [integer!]
][
	cv5_contour_npoints cset idx
]

;--for all these routine idx is the index of identified contour  

cv-contour-points: routine [
    idx         [integer!]
    cap         [integer!]
    return:     [integer!]
    /local
        n needed result [integer!]
][
    result: -1

    if idx >= 0 [
        if cap >= 0 [
            n: cv-contour-npoints idx
            if n >= 0 [
                needed: n * 2
                if cap >= needed [
                    either n = 0 [
                        result: 0
                    ][
                        if xy-cap < needed [
                            if xy-cap > 0 [
                                free as byte-ptr! xy
                            ]

                            xy: as int-ptr! allocate (needed * 4)
                            xy-cap: needed
                        ]

                        result: cv5_contour_points cset idx xy needed
                        if result >= 0 [xy-count: result]
                    ]
                ]
            ]
        ]
    ]

    result
]

cv-contour-x: routine [
    point-idx  [integer!]
    return:    [integer!]
    /local p  [int-ptr!]
][
    either point-idx >= 0 [
        either point-idx < xy-count [
            p: xy + (point-idx * 2)
            p/value
        ][
            -1
        ]
    ][
        -1
    ]
]


cv-contour-y: routine [
    point-idx  [integer!]
    return:    [integer!]
    /local p  [int-ptr!]
][
    either point-idx >= 0 [
        either point-idx < xy-count [
            p: xy + (point-idx * 2) + 1
            p/value
        ][
            -1
        ]
    ][
        -1
    ]
]

contour-points-block: func [
    idx [integer!]
    /local n count points i x y
][
    n: cv-contour-npoints idx
    if n < 0 [return none]

    count: cv-contour-points idx (2 * n)
    if count < 0 [return none]

    points: make block! count
    repeat i count [
        x: cv-contour-x (i - 1)
        y: cv-contour-y (i - 1)
        append/only points reduce [as-pair x y]
    ]
    points
]

cv-contour-bbox: routine [
    idx [integer!]
    return: [integer!]
][
    if bbox-xywh-ready = 0 [
        bbox-xywh: as int-ptr! allocate 16
        bbox-xywh-ready: 1
    ]

    cv5_contour_bbox cset idx bbox-xywh
]



cv-contour-bbox-value: routine [
    offset [integer!]
    return: [integer!]
    /local p [int-ptr!]
][
    p: bbox-xywh + offset
    p/value
]

;--Cette fonction écrit 4 entiers dans le buffer, dans l’ordre x, y, width, heigth.
contour-bbox-block: func [
    idx [integer!]
    /local ok
][
    ok: cv-contour-bbox idx
    if ok = 0 [return none]

    reduce [
        as-pair cv-contour-bbox-value 0 cv-contour-bbox-value 1
        as-pair cv-contour-bbox-value 2 cv-contour-bbox-value 3
    ]
]

;--area for each contour
cv-contour-area: routine [
	idx [integer!]
    return: [float!]
][
	 cv5_contour_area cset idx
]

cv-contours-free: routine [] [
	unless cset = null [cv5_contours_free cset]
]

;*************** videoio *************

 cv-cap-open: routine [
 	index 	[integer!]
 	return: [integer!]
 	/local result [integer!]
 ][
 	cap: cv5_cap_open index
 	either cap = null [result: 0] [result: 1]
	result
 ]
 
 cv-cap-open-file: routine [
 	path [string!]
 	return: [integer!]
 	/local cpath [c-string!] result [integer!]
 ][
 	cpath: as c-string! string/rs-head path
 	cap: cv5_cap_open_file cpath 
 	either cap = null [result: 0] [result: 1]
	result
  ]
 
  cv-cap-read: routine [
 	return: [integer!]
 ][
 	frame: cv5_mat_new
 	cv5_cap_read cap frame
 ]
 
 cv-cap-get: routine [
 	prop 	[integer!]
 	return: [float!]
 	/local ret [float!]
 ][
 	ret: cv5_cap_get cap prop
 ]
 
 cv-cap-set: routine [
 	prop 	[integer!]
 	value	[float!]
 	return:	[integer!]
 ][
 	cv5_cap_set cap prop value
 ]
 
 cv-cap-free: routine [
 ][
 	cv5_cap_free cap
 ]
 
 cv-frame-free: routine [
 ][
 	cv5_cap_free frame
 ]
 
 cv5-writer-open: routine [
 	path-utf8 [string!]
    fourcc4 [string!]
    fps [float!]
    width [integer!]
    height [integer!]
    return: [integer!]
    /local cpath [c-string!] fourcc [c-string!] result [integer!]
 ][
 	cpath: as c-string! string/rs-head path-utf8
 	fourcc: as c-string! string/rs-head fourcc4
 	mat: cv5_writer_open cpath fourcc fps width height
 	either mat = null [result: 0] [result: 1]
	result
 ]
 
 cv-writer-write: routine [
 	return: [integer!]
 ][
 	 cv5_writer_write writer mat
 ]
 
 cv-writer-free: routine [
 ][
 	cv5_writer_free writer
 ]
 
 ;**************** ORB keypoints and matching **************
 
 cv-orb-new: routine [
 	nfeatures [integer!]
 	return: [integer!]
 	/local result [integer!]
 ][
 	orb: cv5_orb_new nfeatures
 	either orb = null [result: 0] [result: 1]
	result
 ]
 
 cv-orb-free: routine [
 ][
 	cv5_orb_free orb
 ]
 
 cv-orb-detect: routine [
 	return: [integer!]
 	/local m [byte-ptr!] result [integer!]
 ][
 	m: cv5_orb_detect orb mat
 	either m = null [result: 0] [result: 1]
	result
 	
 ]
 
 cv-kpset-size: routine [
 	return: [integer!]
 ][
 	cv5_kpset_size kpset
 ]
 
 cv-kp-get: routine [
 	idx [integer!]
 	return: [integer!]
 ][
 	cv5_kp_get kpset idx out1
 ]
 
 cv-kpset-free: routine [][
 	cv5_kpset_free kpset
 ]
 
 cv-match-hamming: routine [
 	cross-check [integer!]
 	cap [integer!]
 	return: [integer!]
 ][
 	cv5_match_hamming a b cross-check out-triples cap
 ]
 
;**************** DNN **************

cv-net-load: routine [
	path-utf8 [string!]
	return: [integer!]
	/local cpath [c-string!] result [integer!]
][
	cpath: as c-string! string/rs-head path-utf8
	net: cv5_net_load cpath
	either net = null [result: 0] [result: 1]
	result
]
 
cv-net-free: routine [
][
	cv5_net_free net
]

cv-net-input: routine [
	width [integer!]
    height [integer!]
    scale [float!]
    mean-b [float!]
    mean-g [float!]
    mean-r [float!]
    swap-rb [integer!]
    return: [integer!]
][
	cv5_net_input net mat width height scale mean-b mean-g mean-r swap-rb
]

cv-net-forward: routine [
	return: [integer!]
	/local result [integer!]
][
	mat: cv5_net_forward net
	either mat = null [result: 0] [result: 1]
	result
]

;**************** YuNet face detector **************

cv-face-new: routine [
	model-path-utf8 [string!]
	score-thresh [float!]
    nms-thresh [float!]
    return: [integer!]
    /local cpath [c-string!] result [integer!]
][
	cpath: as c-string! string/rs-head model-path-utf8
	fd: cv5_face_new cpath score-thresh nms-thresh
	either fd = null [result: 0] [result: 1]
	result
]

cv-face-free: routine [
][
	cv5_face_free fd
]

cv-face-detect: routine [
	 return: [integer!]
	 /local result [integer!]
][
	mat: cv5_face_detect fd mat
	either mat = null [result: 0] [result: 1]
	result
]


;**************** Tools **************

;--for Matrix to Red RGB Image
cv-rgb: routine [
    img [image!]
    flag [integer!]       ; 1 = src, 2 = dst , 3 = video frame
    /local 
    	mat [byte-ptr!]
        handle [ptr-value!] pix [int-ptr!] data [byte-ptr!]
        n [integer!] i [integer!] r [integer!] g [integer!] b [integer!]
        cursor [byte-ptr!]
][
    case [
    	flag = 1 [mat: src]
    	flag = 2 [mat: dst]
    	flag = 3 [mat: frame]
    ]
    n: IMAGE_WIDTH(img/size) * IMAGE_HEIGHT(img/size)
    data: allocate n * 3
    cv5_mat_copy_rgb mat data n * 3
    handle/value: as int-ptr! 0
    pix: image/acquire-buffer img :handle
    cursor: data
    i: 0
    while [i < n] [
        r: cursor/value  cursor: cursor + 1
        g: cursor/value  cursor: cursor + 1
        b: cursor/value  cursor: cursor + 1
        pix/value: (255 << 24) OR (r << 16) OR (g << 8) OR b
        pix: pix + 1
        i: i + 1
    ]
    image/release-buffer img handle/value yes
    free data
]

;--from redCV
rcvElapsed: function [
    "Calculates elapsed time in ms."
    t1 [time!]
    t2 [time!]
][
    d: t2 - t1
    ms: (first d * 3600000)
       + (second d * 60000)
       + (third d * 1000)
    to-integer round ms
]


