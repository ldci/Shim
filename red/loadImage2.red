Red [
	needs: view
]

#system [
    #include %../lib/opencv5.reds
    #include %../lib/cv-image-flags.reds
    #include %../lib/cv-color-conversion.reds
    cv5-current-mat: declare byte-ptr!
]

print ["OS: " OS: system/platform]
print ["Red version: " system/version]

cv-open: routine [
    path [string!]
    return: [integer!]
    /local cpath [c-string!]
][
    cpath: as c-string! string/rs-head path
    cv5-current-mat: cv5_imread cpath IMREAD_COLOR
    either cv5-current-mat = null [0][1]
]

cv-width: routine [
    return: [integer!]
][
    either cv5-current-mat = null [0][
        cv5_mat_width cv5-current-mat]
]

cv-height: routine [
    return: [integer!]
][
	either cv5-current-mat = null [0][
        cv5_mat_height cv5-current-mat]
]

cv-close: routine [] [
    unless cv5-current-mat = null [
        cv5_mat_free cv5-current-mat
        cv5-current-mat: null
    ]
]

cv-rgb: routine [
    img [image!]
    /local handle [ptr-value!] pix [int-ptr!] data [byte-ptr!]
           n [integer!] i [integer!] r [integer!] g [integer!] b [integer!]
           cursor [byte-ptr!]
][
	;cursor est un pointeur de parcours 
	;data reste inchangé pour que free data libère le bloc alloué à son adresse d’origine.
    n: IMAGE_WIDTH(img/size) * IMAGE_HEIGHT(img/size)
    data: allocate n * 3
    cv5_mat_copy_rgb cv5-current-mat data n * 3
    handle/value: as int-ptr! 0
    pix: image/acquire-buffer img :handle
    cursor: data
    i: 0
    while [i < n] [
        r: cursor/value
        cursor: cursor + 1
        g: cursor/value
        cursor: cursor + 1
        b: cursor/value
        cursor: cursor + 1
        pix/value: (255 << 24) OR (r << 16) OR (g << 8) OR b
        pix: pix + 1
        i: i + 1
    ]
    image/release-buffer img handle/value yes
    free data
]

load-cv-image: function [
    path [file! string!]
    /local ok [integer!] w [integer!] h [integer!] img [image!]
][
    ok: cv-open to string! path
    if ok = 0 [return none]
    w: cv-width
    h: cv-height
    if any [w <= 0 h <= 0] [
        cv-close
        return none
    ]
    img: make image! as-pair w h
    cv-rgb img
    cv-close
    img
]

loadImage: does [
	tmp: request-file
	unless none? tmp [
		t1: now/time/precise
		img: load-cv-image to-string tmp
		if none? img [
    		sb1/text: "Impossible to load image"
   			exit
		]
		canvas/image: img
		t2: now/time/precise
		sb1/text: form img/size
		sb2/text: rejoin ["Rendered in: " form round (third (t2 - t1) * 1000) " msec"]
	]
]

;--Red View
view [title "opencv5 test" 
	button "Load Image" [loadImage]
    button "Quit" [quit]
    return
  	canvas: base 640x480 white
  	return
  	sb1: field 100
  	sb2: field 530
]
