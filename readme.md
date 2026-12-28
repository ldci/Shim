# Shim-opencv5
**Build with macOS 27.2.1 (Golden Gate) on ARM-64 processor.**

**A big thank you to Red/Sensei for optimizing the code.** 

*Not tested with Windows or Linux.*

**Experimental code without garanties.**

*Since we're using routines, the code must be compiled with red-toolchain.*

## Required files

1. openCV 5.0.5 [https://opencv.org/opencv-5/](https://opencv.org/opencv-5/)
1. shim (see Shim/src directory)
2. cMake (version 3.24.2)
3. Red language [https://www.red-lang.org](https://www.red-lang.org)

## Directories

*Shim/src directory*: You must use this directory to compile Shim's C++ source code with cMkake.After compilation, you will obtain a dynamic library (libopencv5c.dylib) that should be copied to /usr/local/lib. 

*Shim/lib directory*: Several libraries written in Red/System or Red. Two are essential: *opencv5.reds*, which allows you to import C++ functions from the dynamic library, and *cv-routines.red*, which contains all the calls to the libraries, as well as the global variables declared (in #system [...]) for the test programs written in Red. 

Of course, you can define pointers as local variables within the body of routines. But be careful: different modules use the same pointer, for example, to read and write data or to free it. That's why I chose to use global variables.

*Shim/images directory*: Some images used for testing.

*Shim/red_System*: Examples written using Red/System. This code is designed to test communication between Red/System and the dynamic library containing the C++ functions.

*Shim/red*: Various examples written using Red.




