Red [
	needs: view
]

#system [
    #include %../lib/opencv5.reds
    #include %../lib/cv-image-flags.reds
    #include %../lib/cv-color-conversion.reds
    #include %../lib/cv-mat-types.reds
    src: declare byte-ptr!
    dst: declare byte-ptr!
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

cv-color: routine [
	code [integer!]
	return: [integer!]
][
	cv5_cvt_color src dst code
]

cv-open: routine [
    path [string!]
    return: [integer!]
    /local cpath [c-string!]
][
    cpath: as c-string! string/rs-head path
    src: cv5_imread cpath IMREAD_COLOR
    dst: cv5_mat_create cv-width cv-height CV_8UC3
    either any [src = null dst = null] [
        0
    ][
        cv-color COLOR_RGB2XYZ
    ]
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

cv-rgb: routine [
    img [image!]
    use-dst [integer!]       ; 0 = src, 1 = dst
    /local 
    	mat [byte-ptr!]
        handle [ptr-value!] pix [int-ptr!] data [byte-ptr!]
        n [integer!] i [integer!] r [integer!] g [integer!] b [integer!]
        cursor [byte-ptr!]
][
    mat: either use-dst = 0 [src][dst]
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

loadImage: does [
	imgFile: to-string request-file
	t1: now/time/precise
	cv-open imgFile
	img1: make image! as-pair cv-width cv-height 
	cv-rgb img1 0
	img2: make image! as-pair cv-width cv-height
	cv-rgb img2 1
	t2: now/time/precise
	im1/image: img1
    im2/image: img2
	f/text: rejoin ["Loaded and rendered in: " form rcvElapsed t1 t2 " ms"]
]



;--Red View

view [
	title "XYZ" 
    button "Load Image" [loadImage]
    button "Quit" [cv-close quit]
    return 
    im1: image 256x256
    im2: image 256x256
    return
    f: field 522 center
]
