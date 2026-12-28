Red/System [
]

;#define CV_CHAIN_CODE   			[0]
;#define CV_CHAIN_APPROX_NONE 		[1]
;#define CV_CHAIN_APPROX_SIMPLE 	[2]
;#define CV_CHAIN_APPROX_TC89_L1 	[3]
;#define CV_CHAIN_APPROX_TC89_KCOS 	[4]

#enum CVContourMethod! [
    CV_CHAIN_CODE: 0
    CV_CHAIN_APPROX_NONE: 1
    CV_CHAIN_APPROX_SIMPLE: 2
    CV_CHAIN_APPROX_TC89_L1: 3
    CV_CHAIN_APPROX_TC89_KCOS: 4
]

;CHAIN_APPROX_NONE 
;stores absolutely all the contour points. That is, any 2 subsequent points (x1,y1) and ;(x2,y2) of the contour will be either horizontal, vertical or diagonal neighbors, that ;is, max(abs(x1-x2),abs(y2-y1))==1.
;CHAIN_APPROX_SIMPLE 
;compresses horizontal, vertical, and diagonal segments and leaves only their end points. ;For example, an up-right rectangular contour is encoded with 4 points.
;CHAIN_APPROX_TC89_L1 
;applies one of the flavors of the Teh-Chin chain approximation algorithm [272]
;CHAIN_APPROX_TC89_KCOS 
;applies one of the flavors of the Teh-Chin chain approximation algorithm [272]

#enum CVContourMode! [
	CV_RETR_EXTERNAL: 0
	CV_RETR_LIST: 1
	CV_RETR_CCOMP: 2
	CV_RETR_TREE: 3
	CV_RETR_FLOODFILL: 4
]


;cv2.RETR_EXTERNAL = 0 — Retrieves only the extreme outer contours, ignoring any nested contours or holes inside objects.
;cv2.RETR_LIST = 1 — Retrieves all contours without establishing any hierarchical relationships.
;cv2.RETR_CCOMP = 2 — Retrieves all contours and organizes them into a two-level hierarchy (external boundaries and holes).
;cv2.RETR_TREE = 3 — Retrieves all contours and reconstructs a full hierarchy of nested contours.
;cv2.RETR_FLOODFILL = 4 — Flood-fill based contour retrieval mode.