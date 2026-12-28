Red/System []

#import [
    "/usr/local/lib/libopencv5c.dylib" cdecl [
        shim_test_add: "shim_test_add" [
            a [integer!]
            b [integer!]
            return: [integer!]
        ]
    ]
]

result: shim_test_add 2 3
if result = 5 [
    print-line "Appel du shim: OK."
]