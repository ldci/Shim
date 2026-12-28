Red [
	needs: view
]
#include %../lib/cv-routines.red

index: 0	;--default camera

open-video: does [
	tmp: request-file 
    status: cv-cap-open-file to string! tmp

    if status = 1 [
        w: to integer! cv-cap-get 3
        h: to integer! cv-cap-get 4
        img1: make image! as-pair w h
        b1/enabled?: b2/enabled?: true
        f/text: "Video Loaded"
    ]
]

capture-frame: does [
    ret: cv-cap-read
    either ret = 1 [
        cv-rgb img1 3
        preview/image: img1
    ][
        preview/rate: none      ; fin du fichier, ou erreur de lecture
        f/text: "End of File"
    ]
]



view [
	title "Reading video"  
	button "Open Video" [open-video]
	b1: button "Start" 50 	[preview/rate: 0:0:0.04 f/text: "Reading Video"]
	b2: button "Stop" 50 [preview/image: black preview/rate: none  f/text: "Video Paused"]
	button "Quit" 50 [preview/rate: none cv-cap-free quit]
	return 
	preview: base 320x240 black on-time [capture-frame]
	return
	f: field 320
	do [b1/enabled?: b2/enabled?: false]
]