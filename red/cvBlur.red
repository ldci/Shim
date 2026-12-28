Red [
	needs: view
]

#include %../lib/cv-routines.red

loadImage: does [
	imgFile: to-string request-file
	t1: now/time/precise
	cv-open imgFile -1
	w: cv-width 
	h: cv-height
	img1: make image! as-pair w h
	cv-rgb img1 1
	img2: make image! as-pair w h
	cv-gaussian-blur 11 11 2.5 2.5
	cv-rgb img2 2
	t2: now/time/precise
	im1/image: img1
    im2/image: img2
	f/text: rejoin ["Loaded and rendered in: " form rcvElapsed t1 t2 " ms"]
]

;--Red View
view [
	title "Gaussian Blur" 
    button "Load Image" [loadImage]
    button "Quit" [cv-close quit]
    return 
    im1: image 256x256
    im2: image 256x256
    return
    f: field 522 center
]
