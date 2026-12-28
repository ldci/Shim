Red [
	needs: view
]

#include %../lib/cv-routines.red
 

;--Red View

codes: ["Vertical" 0 "Horizontal" 1 "Both" -1]
labels: [ "Vertical" "Horizontal" "Both"]

loadImage: func [] [
	imgFile: to-string request-file
	t1: now/time/precise
	cv-open imgFile	-1								;--create src and dst matrices
	img1: make image! as-pair cv-width cv-height 	;--create red image
	cv-rgb img1 1									;--matrix to rgb image
	img2: make image! as-pair cv-width cv-height	;--create red image
	cv-flip 0 										;--flip for dst
	cv-rgb img2 2									;--matrix to rgb image
	t2: now/time/precise
	f/text: rejoin ["Loaded and rendered in: " form rcvElapsed t1 t2 " ms"]
	im1/image: img1									;--update image 1 (src)
    im2/image: img2									;--update image 2 (dst)	
	dd/selected: 1
]


view [
	title "Flip Image" 
    button "Load Image" [loadImage]
    text "Orientation" middle
    dd: drop-down 100 data codes
    on-change [
    	t1: now/time/precise
    	label: pick labels face/selected
        code: select codes label
    	cv-flip code
    	cv-rgb img2 2
    	t2: now/time/precise
    	im2/image: img2
    	f/text: rejoin ["Rendered in: " form rcvElapsed t1 t2 " ms"]
    ]
    select 1
    pad 160x0
    button 45 "Quit" [cv-close quit]
    return 
    im1: image 256x256
    im2: image 256x256
    return
    f: field 522 center
]
