#!/usr/local/bin/red-cli
Red [
]
;--No compilation
make-matrix: function [
    rows   [integer!]
    cols   [integer!]
    values [block!]
    /local matrix row start
][
    if (length? values) <> (rows * cols) [return none]
    matrix: copy []
    start: 1
    repeat i rows [
    	;print start
        row: copy/part at values start cols
        append/only matrix row
        start: start + cols
    ]
    matrix
]

;--test
m: make-matrix 3 3 [1 2 3 4 5 6 7 8 9] ;->[[1 2 3] [4 5 6] [7 8 9]]
prin ["m matrix = "]
probe m