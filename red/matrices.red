Red [
]

#include %../lib/cv-routines.red
print ["OS: " OS: system/platform]
print ["Red version: " system/version]

create-matrices: routine [
	return: [integer!]
    /local
    m0 		[byte-ptr!]
    m1 		[byte-ptr!]
    m2 		[byte-ptr!]
    m3 		[byte-ptr!]
    w h 	[integer!]
][
	
	w: 320
    h: 240
    print ["Opencv version: " cv5_version lf]
    ;--generate matrices 
    m0: cv5_mat_create w h CV_8UC1
    print ["m0: " cv5_mat_type m0 " must be: " CV_8UC1 lf]
    m1: cv5_mat_create w h CV_8UC3
    print ["m1: " cv5_mat_type m1 " must be: " CV_8UC3 lf]
    m2: cv5_mat_create w h CV_16UC3
    print ["m2: " cv5_mat_type m2 " must be: " CV_16UC3 lf]
    m3: cv5_mat_create w h CV_32FC3
    print ["m3: " cv5_mat_type m3 " must be: " CV_32FC3 lf]
    
    ;--free matrices 
    cv5_mat_free m0
    cv5_mat_free m1
    cv5_mat_free m2
    cv5_mat_free m3
    1
]

print ["Routine returned: " create-matrices lf]


