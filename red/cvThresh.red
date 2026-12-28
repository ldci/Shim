Red [
	needs: view
]

#include %../lib/cv-routines.red

;--for binary or grayscale images
; ThresholdTypes
codes: [
	"TRESH_BINARY" 0
	"THRESH_BINARY_INV" 1
	"THRESH_TRUNC" 2
	"THRESH_TOZERO" 3
	"THRESH_TOZERO_INV" 4
]

labels: [
	"TRESH_BINARY" 
	"THRESH_BINARY_INV" 
	"THRESH_TRUNC" 
	"THRESH_TOZERO" 
	"THRESH_TOZERO_INV" 
]

thresh: 127.0
maxval: 255.0
op: 0

loadImage: does [
	imgFile: to-string request-file
	t1: now/time/precise
	cv-open imgFile 0	;--load as grayscale image
	w: cv-width 
	h: cv-height
	img1: make image! as-pair w h
	cv-rgb img1 1
	img2: make image! as-pair w h
	cv-threshold thresh maxval op
	cv-rgb img2 2
	t2: now/time/precise
	f/text: rejoin ["Loaded and rendered in: " form rcvElapsed t1 t2 " ms"]
	dd/selected: 1
	fcode/text: "0" 
]

;--Red View
view [
	title "Thresholding" 
    button "Load Image" [
        loadImage
        im1/image: img1
        im2/image: img2
    ]
    text"Operator" middle
    dd: drop-down 160 data codes
    on-change [
    	t1: now/time/precise
    	label: pick labels face/selected
        op: select codes label
    	fcode/text: form op 
    	cv-threshold thresh maxval op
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
