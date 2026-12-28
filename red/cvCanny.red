Red [
	needs: view
]

#include %../lib/cv-routines.red
;--




loadImage: does [
	imgFile: to-string request-file
	t1: now/time/precise
	cv-open imgFile -1
	w: cv-width 
	h: cv-height
	img1: make image! as-pair w h
	cv-rgb img1 1
	img2: make image! as-pair w h
	cv-canny 50.0 150.0
	cv-rgb img2 2
	t2: now/time/precise
	f/text: rejoin ["Loaded and rendered in: " form rcvElapsed t1 t2 " ms"]
	im1/image: img1
    im2/image: img2
]

;--Red View

view [
	title "Canny filter" 
    button "Load Image" [loadImage]
    button "Quit" [cv-close quit]
    return 
    im1: image 256x256
    im2: image 256x256
    return
    f: field 522 center
]
