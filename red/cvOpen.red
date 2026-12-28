Red [
]

#system [
    #include %../lib/opencv5.reds
]

cv-open: routine [
    path [string!]
    return: [integer!]
    /local cpath [byte-ptr!] mat [byte-ptr!]
][
    cpath: string/rs-head path
    mat: cv5_imread as c-string! cpath 1
    either mat = null [0] [1]
]

print ["OS: " OS: system/platform]
print ["Red version: " system/version]
home: select list-env "HOME"
imgFile: rejoin [home "/Programmation/Red_ARM/code/shim/images/test.png"]
probe cv-open imgFile