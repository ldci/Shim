Red [
	needs: view
]

#system [
    #include %../lib/opencv5.reds
    src: declare byte-ptr!
]

print ["OS: " OS: system/platform]
print ["Red version: " system/version]
home: select list-env "HOME"
imgFile: rejoin [home "/Programmation/Red_ARM/code/shim/images/diamond.png"]

cv-open: routine [
    path [string!]
    return: [integer!]
    /local cpath [c-string!]
][
    cpath: as c-string! string/rs-head path
    src: cv5_imread cpath 1
    either src = null [0][1]
]

cv-width: routine [
    return: [integer!]
][
    either src = null [0][cv5_mat_width src]
]

cv-height: routine [
    return: [integer!]
][
	either src = null [0][cv5_mat_height src]
]

cv-get-mat-address: routine [
	return: [integer!]
][
	as integer! src
]

mat1: cv-open imgFile
print ["cv-open " mat1 ]



if mat1 <> 0 [
	print ["Mat address " cv-get-mat-address]
	print ["Width : " cv-width]
	print ["Height: " cv-height]
]

img: load to-file imgFile
if image? img [
    view [title "Test" image img]
]