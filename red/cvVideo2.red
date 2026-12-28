Red [
	needs: view
]
#include %../lib/cv-routines.red

index: 0	;--default camera

activate-camera: does [
    status: cv-cap-open index

    either status = 0 [
        f/text: "Camera absent"
    ]
	[
    	cv-cap-set 3 640.0				;--set width
    	cv-cap-set 4 480.0				;--set height
    	w: to integer! cv-cap-get 3		;--get width
    	h: to integer! cv-cap-get 4		;--get height
    	img1: make image! as-pair w h
    	f/text: "Camera present"
    	b1/enabled?: b2/enabled?: true
    ]
]

capture-frame: does [
    ret: cv-cap-read
    if ret = 1 [
        cv-rgb img1 3
        preview/image: img1
    ]
]


view [
	title "Camera"  
	button "Activate Camera" [activate-camera]
	b1: button "Start" 50 	[preview/rate: 0:0:0.04 ]
	b2: button "Stop" 50 [preview/image: black preview/rate: none]
	button "Quit" 50 [ preview/rate: none cv-cap-free quit]
	return 
	preview: image 320x240 black on-time [capture-frame]
	return
	f: field 320
	do [b1/enabled?: b2/enabled?: false]
]