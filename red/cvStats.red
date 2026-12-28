Red [
	needs: view
]

#include %../lib/cv-routines.red
flag: false

;--Red View
;--grayscale images are required 
loadImage: does [
	imgFile: to-string request-file
	t1: now/time/precise
	cv-open imgFile	0								;--create src as grayscale
	img1: make image! as-pair cv-width cv-height 	;--create red image
	iSize: cv-width * cv-height						;--mat size
	str: form cv-count-nonzero						;--non zero values in mat
	result/text: rejoin [ "Non-zero count: " str " / " iSize lf]
	append result/text rejoin [ "Mean value: " form to integer! cv-mean lf] 	;--mean value
	append result/text rejoin ["Min Max Location: " form cv-min-max-loc lf] 	;--should be 1
	append result/text rejoin ["Min Value: " form to integer! cv-min-value lf]	;--min value
	append result/text rejoin ["Max Value: " form to integer! cv-max-value lf]	;--max value
	x: cv-min-location-x y: cv-min-location-y minxy: as-pair x y				;--min value location
	append result/text rejoin ["Min Value Location: " form minxy " (red)" lf]		
	x: cv-max-location-x y: cv-max-location-y maxxy: as-pair x y				;--max value location
	append result/text rejoin ["Max Value Location: " form maxxy " (green)" lf]		
	cv-rgb img1 1									;--matrix to rgb image
	t2: now/time/precise
	;--for min-max locations
	plot: compose [
    	line-width 2
    	fill-pen red
    	pen red
    	circle (minxy) 5
    	fill-pen green
    	pen green
    	circle (maxxy) 5
	]
	marked: copy img1
	either flag [im1/image: draw marked plot][im1/image: img1]
	f/text: rejoin ["Loaded and rendered in: " form rcvElapsed t1 t2 " ms"]
]


view [
	title "Image Stats" 
    button "Load Image" [loadImage]
    check "Visualise min max" false [
    	flag: face/data
    	either flag [im1/image: draw marked plot][im1/image: img1]
    ]
    pad 220x0
    button 45 "Quit" 	[cv-close quit]
    return 
    im1: image 256x256
    result: area 256x128
    return
    f: field 522 center
]
