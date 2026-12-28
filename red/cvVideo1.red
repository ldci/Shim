Red [
	needs: view
]
#include %../lib/cv-routines.red

index: 0	;--default camera

activate-camera: does [
	status: cv-cap-open index 
	cv-cap-set 3 640.0	;--set width
	cv-cap-set 4 480.0	;--set height
	w: cv-cap-get 3 	;--get width
	h: cv-cap-get 4		;--get height
	
	either status = 1 [f/text: "Camera present"]["Camera absent"]
	if status = 1 [
		result/text: rejoin [ "Default camera: " form index lf]
		append result/text rejoin ["Width: " form w lf]
		append result/text rejoin ["Height: " form h lf]
		ret: cv-cap-read
		if ret = 1 [append result/text rejoin ["Reading frame " lf]]
	]
	
	w: to integer! w
	h: to integer! h
	img1: make image! as-pair w h
	cv-rgb img1 3
	im1/image: img1
]



view [
	title "Camera"  
	button "Activate Camera" [activate-camera]
	button "Quit" [cv-cap-free quit]
	return 
	im1: image 320x240
	result: area 320x240
	return
	f: field 320
]