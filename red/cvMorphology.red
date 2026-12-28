Red [
	needs: view
]

#include %../lib/cv-routines.red

; MorphShapes:
MORPH_RECT: 0
MORPH_CROSS: 1
MORPH_ELLIPSE: 2


codes: [
	"MORPH_ERODE" 0
	"MORPH_DILATE" 1
	"MORPH_OPEN" 2
	"MORPH_CLOSE" 3
	"MORPH_GRADIENT" 4
	"MORPH_TOPHAT" 5
	"MORPH_BLACKHAT" 6
]

labels: [
	"MORPH_ERODE" 
	"MORPH_DILATE" 
	"MORPH_OPEN" 
	"MORPH_CLOSE" 
	"MORPH_GRADIENT" 
	"MORPH_TOPHAT" 
	"MORPH_BLACKHAT" 
]

op: 0				;--MORPH_ERODE
kshape: MORPH_RECT	;--sturing element : rectangle
kw: 7				;--ksize width
kh: 7				;--ksize heigth
iter: 1				;--number of iterations

loadImage: does [
	imgFile: to-string request-file
	t1: now/time/precise
	cv-open imgFile -1
	w: cv-width 
	h: cv-height
	img1: make image! as-pair w h
	cv-rgb img1 1
	img2: make image! as-pair w h
	cv-morphology 0 kshape kw kh iter
	cv-rgb img2 2
	t2: now/time/precise
	f/text: rejoin ["Loaded and rendered in: " form rcvElapsed t1 t2 " ms"]
	im1/image: img1
    im2/image: img2
	dd/selected: 1
	fcode/text: "0" 
]

;--Red View
view [
	title "Morphology" 
    button "Load Image" [loadImage]
    text"Operator" middle
    dd: drop-down 150 data codes
    on-change [
    	t1: now/time/precise
    	label: pick labels face/selected
        op: select codes label
        ;op: face/selected - 1
    	fcode/text: form op 
    	cv-morphology op kshape kw kh iter
    	cv-rgb img2 2
    	t2: now/time/precise
    	im2/image: img2
    	f/text: rejoin ["Rendered in: " form rcvElapsed t1 t2 " ms"]
    ]
    select 1
    text 35 "Code" center middle
    fcode: field 50 center
    button 45 "Quit" [cv-close quit]
    return 
    im1: image 256x256
    im2: image 256x256
    return
    f: field 522 center
    do [ fcode/text: "0" fcode/enabled?: false]
]
