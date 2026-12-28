Red/System []

#import [
    "/usr/local/lib/libopencv5c.dylib" cdecl [
        cv5_version: "cv5_version" [
            return: [c-string!]
        ]
    ]
]

print [" OpenCV Version: " cv5_version lf]
