Red [
	needs: view
]

#include %../lib/cv-routines.red
 
;--Red View

codes: ["COLOR_RGB2GRAY" 7 "COLOR_RGB2BGR" 4 "COLOR_RGB2XYZ" 33 
		"COLOR_RGB2YCrCb" 37 "COLOR_RGB2HSV" 41 "COLOR_RGB2HLS" 53 
		"COLOR_RGB2YUV" 83 "COLOR_RGB2Lab" 45 "COLOR_RGB2Luv" 51
	    "COLOR_RGB2HSV_FULL" 67
]
labels: ["COLOR_RGB2GRAY" "COLOR_RGB2BGR" "COLOR_RGB2XYZ" 
		"COLOR_RGB2YCrCb" "COLOR_RGB2HSV"  "COLOR_RGB2HLS" 
		"COLOR_RGB2YUV"  "COLOR_RGB2Lab" "COLOR_RGB2Luv" 
		"COLOR_RGB2HSV_FULL"
]

loadImage: func [] [
	imgFile: to-string request-file
	t1: now/time/precise
	cv-open imgFile	-1								;--create src and dst matrices
	img1: make image! as-pair cv-width cv-height 	;--create red image
	cv-rgb img1 1									;--matrix to rgb image
	img2: make image! as-pair cv-width cv-height	;--create red image
	cv-color 7 										;--grayscale conversion for dst
	cv-rgb img2 2									;--matrix to rgb image
	t2: now/time/precise
	f/text: rejoin ["Loaded and rendered in: " form rcvElapsed t1 t2 " ms"]
	im1/image: img1									;--update image 1 (src)
    im2/image: img2									;--update image 2 (dst)
	;--default grayscale for drop-down and fcode
	dd/selected: 1
	fcode/text: "7"
]


view [
	title "Color Conversion" 
    button "Load Image" [loadImage]
    text "Color Space" middle
    dd: drop-down 180 data codes
    on-change [
    	t1: now/time/precise
    	label: pick labels face/selected
        code: select codes label
    	fcode/text: form code 
    	cv-color code
    	cv-rgb img2 2
    	t2: now/time/precise
    	im2/image: img2
    	f/text: rejoin ["Rendered in: " form rcvElapsed t1 t2 " ms"]
    ]
    select 1
    text 35 "Code" middle
    fcode: field 30 center
    button 45 "Quit" [cv-close quit]
    return 
    im1: image 256x256
    im2: image 256x256
    return
    f: field 522 center
    do [fcode/text: "7" fcode/enabled?: false]
]
