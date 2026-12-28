Red [
	needs: view
]
#include %../lib/cv-routines.red
;--for test
home: select list-env "HOME"
imgFile: rejoin [home "/Programmation/Red_ARM/code/shim/images/blob.jpg"]

mode: 0		;--CV_RETR_EXTERNAL
method: 1 	;--CV_CHAIN_APPROX_NONE
idx: idx2: 0
flag: 2
cap: 0
x: 0
y: 0

loadImage: does [
	tmp: request-file
	imgFile: to-string tmp
	cv-open imgFile 0 ;--grayscale 
	w: cv-width 
	h: cv-height
	img1: make image! as-pair w h
	cv-rgb img1 1
	im1/image: img1
	img2: make image! as-pair w h
	cv-canny 30.0 200.0
	cv-rgb img2 2
	either flag = 1 [im1/image: img1] [im1/image: img2]
]

find-countours: does [
	contours: cv-find-contours mode method flag
	result/text: rejoin [ "Contour Memory Address: " form contours lf]
	
	;--getting the number of contours
	cSize: cv_contours_size
	append result/text rejoin ["Number of Contours: " form cSize lf] 
	
	;--getting the number of points for each contour	
	repeat i cSize [
		idx: i - 1
		cNpoints: cv-contour-npoints idx
		append result/text rejoin ["Contour " form idx ", Number of points: " form cNpoints lf]
	]
	
	;--getting the area for each contour
	repeat i cSize [
		idx: i - 1
		cArea: cv-contour-area idx
		append result/text rejoin ["Contour " form idx ", Area: " form cArea lf]
	]
	
	
	;--allocate memory for points coordinates
	repeat i cSize [
		idx: i - 1
		cNpoints: cv-contour-npoints idx
		cap: 2 * cNpoints
		;print ["Result idx:" form idx cv-contour-points idx cap]
		cv-contour-points idx cap
	]
	
	;--getting points coordinates 
	coordinates: make block! cSize
	repeat i cSize [
    	idx: i - 1
    	coords: contour-points-block idx
    	append/only coordinates coords
	]
	
	;--getting boxes coordinates
	boxes: make block! cSize
	repeat i cSize [
    	idx: i - 1
    	append/only boxes contour-bbox-block idx
	]
	
	;--drawing bounding boxes
	n: length? boxes
	repeat i n [
		coord: boxes/:i
		xy: first coord
		csize: second coord
		plot: compose [
    		line-width 2
    		pen red
    		box (xy) (xy + csize)
		]
		im1/image: draw img1 plot
	]
]

view [title "Contours" 
	button "Load Image" [loadImage find-countours]
	text 40 "Mode" middle
	drop-down 160 data ["CV_RETR_EXTERNAL" "CV_RETR_LIST" "CV_RETR_CCOMP" "CV_RETR_TREE" 
	"CV_RETR_FLOODFILL"]
	on-change [mode: face/selected mode: mode - 1 find-countours]
	select 1
	text 50 "Method" middle
	drop-down 210 data ["CV_CHAIN_CODE" "CV_CHAIN_APPROX_NONE" "CV_CHAIN_APPROX_SIMPLE" 
	"CV_CHAIN_APPROX_TC89_L1" "CV_CHAIN_APPROX_TC89_KCOS"]
	on-change [method: face/selected method: method - 1 find-countours]
	select 1
	button "Quit" [cv-close cv-contours-free quit]
	return
	im1: image 512x512
	result: area 256x512
]