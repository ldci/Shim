Red/System []

#import [
    "/usr/local/lib/libopencv5c.dylib" cdecl [
    	; --- Version et erreurs -----------------------------------------
        cv5_version: "cv5_version" [
            return: [c-string!]
        ]
        cv5_last_error: "cv5_last_error" [
            return: [c-string!]
        ]
		; --- Mat --------------------------------------------------------
        cv5_mat_new: "cv5_mat_new" [
            return: [byte-ptr!]
        ]
        cv5_mat_create: "cv5_mat_create" [
            width [integer!]
            height [integer!]
            cvtype [integer!]
            return: [byte-ptr!]
        ]
        cv5_mat_free: "cv5_mat_free" [
            mat [byte-ptr!]
        ]
        
        cv5_mat_width: "cv5_mat_width" [
            mat [byte-ptr!]
            return: [integer!]
        ]
        cv5_mat_height: "cv5_mat_height" [
            mat [byte-ptr!]
            return: [integer!]
        ]
        cv5_mat_channels: "cv5_mat_channels" [
            mat [byte-ptr!]
            return: [integer!]
        ]
        cv5_mat_type: "cv5_mat_type" [
   			m [byte-ptr!]
    		return: [integer!]
		]
		cv5_mat_empty: "cv5_mat_empty" [
   			m [byte-ptr!]
   		 	return: [integer!]
		]
        cv5_mat_copy_rgb: "cv5_mat_copy_rgb" [
            mat [byte-ptr!]
            dst [byte-ptr!]
            dst-size [integer!]
            return: [integer!]
        ]
        cv5_mat_from_rgb: "cv5_mat_from_rgb" [
            mat [byte-ptr!]
            rgb [byte-ptr!]
            width [integer!]
            height [integer!]
            return: [integer!]
        ]
        cv5_mat_dims: "cv5_mat_dims" [
            mat [byte-ptr!]
            return: [integer!]
        ]
        cv5_mat_dim: "cv5_mat_dim" [
            mat [byte-ptr!]
            i [integer!]
            return: [integer!]
        ]
        cv5_mat_total: "cv5_mat_total" [
            mat [byte-ptr!]
            return: [integer!]
        ]
        
        cv5_mat_f32_at: "cv5_mat_f32_at" [
            mat [byte-ptr!]
            idx [integer!]
            return: [float!]
        ]
        
        ; --- Image codecs -----------------------------------------------
        cv5_imwrite: "cv5_imwrite" [
            filename [c-string!]
            mat [byte-ptr!]
            return: [integer!]
        ]
        cv5_imread: "cv5_imread" [
            filename [c-string!]
            flags [integer!]
            return: [byte-ptr!]
        ]
                
        ; --- Image processing ------------------------------------------
        cv5_cvt_color: "cv5_cvt_color" [
            src [byte-ptr!]
            dst [byte-ptr!]
            code [integer!]
            return: [integer!]
        ]
        cv5_gaussian_blur: "cv5_gaussian_blur" [
            src [byte-ptr!]
            dst [byte-ptr!]
            kw [integer!]
            kh [integer!]
            sigma-x [float!]
            sigma-y [float!]
            return: [integer!]
        ]
        cv5_canny: "cv5_canny" [
            src [byte-ptr!]
            dst [byte-ptr!]
            threshold1 [float!]
            threshold2 [float!]
            return: [integer!]
        ]
        cv5_resize: "cv5_resize" [
            src [byte-ptr!]
            dst [byte-ptr!]
            width [integer!]
            height [integer!]
            interpolation [integer!]
            return: [integer!]
        ]
        cv5_flip: "cv5_flip" [
            src [byte-ptr!]
            dst [byte-ptr!]
            flip-code [integer!]
            return: [integer!]
        ]
        cv5_count_nonzero: "cv5_count_nonzero" [
            mat [byte-ptr!]
            return: [integer!]
        ]
        
        cv5_threshold: "cv5_threshold" [
            src [byte-ptr!]
            dst [byte-ptr!]
            thresh [float!]
            maxval [float!]
            ttype [integer!]
            out1 [float-ptr!]
            return: [integer!]
        ]
        cv5_median_blur: "cv5_median_blur" [
            src [byte-ptr!]
            dst [byte-ptr!]
            ksize [integer!]
            return: [integer!]
        ]
        cv5_sobel: "cv5_sobel" [
            src [byte-ptr!]
            dst [byte-ptr!]
            dx [integer!]
            dy [integer!]
            ksize [integer!]
            return: [integer!]
        ]
        cv5_laplacian: "cv5_laplacian" [
            src [byte-ptr!]
            dst [byte-ptr!]
            ksize [integer!]
            return: [integer!]
        ]
		cv5_equalize_hist: "cv5_equalize_hist" [
            src [byte-ptr!]
            dst [byte-ptr!]
            return: [integer!]
        ]
        cv5_morphology: "cv5_morphology" [
            src [byte-ptr!]
            dst [byte-ptr!]
            op [integer!]
            shape [integer!]
            kw [integer!]
            kh [integer!]
            iterations [integer!]
            return: [integer!]
        ]
		cv5_absdiff: "cv5_absdiff" [
            a [byte-ptr!]
            b [byte-ptr!]
            dst [byte-ptr!]
            return: [integer!]
        ]
        cv5_add_weighted: "cv5_add_weighted" [
            a [byte-ptr!]
            alpha [float!]
            b [byte-ptr!]
            beta [float!]
            gamma [float!]
            dst [byte-ptr!]
            return: [integer!]
        ]
        cv5_mean: "cv5_mean" [
            mat [byte-ptr!]
            out4 [float-ptr!]
            return: [integer!]
        ]
        
        cv5_rotation_matrix: "cv5_rotation_matrix" [
            cx [float!]
            cy [float!]
            angle [float!]
            scale [float!]
            out6 [float-ptr!]
            return: [integer!]
        ]
        cv5_warp_affine: "cv5_warp_affine" [
            src [byte-ptr!]
            dst [byte-ptr!]
            m6 [float-ptr!]
            width [integer!]
            height [integer!]
            interpolation [integer!]
            return: [integer!]
        ]
        cv5_match_template: "cv5_match_template" [
            img [byte-ptr!]
            templ [byte-ptr!]
            result [byte-ptr!]
            method [integer!]
            return: [integer!]
        ]
        cv5_min_max_loc: "cv5_min_max_loc" [
            mat [byte-ptr!]
            vals2 [float-ptr!]
            locs4 [int-ptr!]
            return: [integer!]
        ]
        
        ; --- Contours ---------------------------------------------------
		

        cv5_find_contours: "cv5_find_contours" [
            mat [byte-ptr!]
            mode [integer!]
            method [integer!]
            return: [byte-ptr!]
        ]
        cv5_contours_size: "cv5_contours_size" [
            cset [byte-ptr!]
            return: [integer!]
        ]
        cv5_contour_npoints: "cv5_contour_npoints" [
            cset [byte-ptr!]
            idx [integer!]
            return: [integer!]
        ]
        cv5_contour_points: "cv5_contour_points" [
            cset [byte-ptr!]
            idx [integer!]
            xy [int-ptr!]
            cap [integer!]
            return: [integer!]
        ]
        cv5_contour_area: "cv5_contour_area" [
            cset [byte-ptr!]
            idx [integer!]
            return: [float!]
        ]
        cv5_contour_bbox: "cv5_contour_bbox" [
            cset [byte-ptr!]
            idx [integer!]
            xywh4 [int-ptr!]
            return: [integer!]
        ]
        cv5_contours_free: "cv5_contours_free" [
            cset [byte-ptr!]
        ]

		; --- Video capture ---------------------------------------------
        cv5_cap_open: "cv5_cap_open" [
            index [integer!]
            return: [byte-ptr!]
        ]
        cv5_cap_open_file: "cv5_cap_open_file" [
            path-utf8 [c-string!]
            return: [byte-ptr!]
        ]
        cv5_cap_read: "cv5_cap_read" [
            cap [byte-ptr!]
            frame [byte-ptr!]
            return: [integer!]
        ]
        cv5_cap_get: "cv5_cap_get" [
            cap [byte-ptr!]
            prop [integer!]
            return: [float!]
        ]
        cv5_cap_set: "cv5_cap_set" [
            cap [byte-ptr!]
            prop [integer!]
            value [float!]
            return: [integer!]
        ]
        cv5_cap_free: "cv5_cap_free" [
            cap [byte-ptr!]
        ]
        
        ; --- Video writer ----------------------------------------------

        cv5_writer_open: "cv5_writer_open" [
            path-utf8 [c-string!]
            fourcc4 [c-string!]
            fps [float!]
            width [integer!]
            height [integer!]
            return: [byte-ptr!]
        ]
        cv5_writer_write: "cv5_writer_write" [
            writer [byte-ptr!]
            mat [byte-ptr!]
            return: [integer!]
        ]
        cv5_writer_free: "cv5_writer_free" [
            writer [byte-ptr!]
        ]
        
        ; --- ORB keypoints and matching -------------------------------

        cv5_orb_new: "cv5_orb_new" [
            nfeatures [integer!]
            return: [byte-ptr!]
        ]
        cv5_orb_free: "cv5_orb_free" [
            orb [byte-ptr!]
        ]
        cv5_orb_detect: "cv5_orb_detect" [
            orb [byte-ptr!]
            mat [byte-ptr!]
            return: [byte-ptr!]
        ]
        cv5_kpset_size: "cv5_kpset_size" [
            kpset [byte-ptr!]
            return: [integer!]
        ]
        cv5_kp_get: "cv5_kp_get" [
            kpset [byte-ptr!]
            idx [integer!]
            out5 [float-ptr!]
            return: [integer!]
        ]
        cv5_kpset_free: "cv5_kpset_free" [
            kpset [byte-ptr!]
        ]
        cv5_match_hamming: "cv5_match_hamming" [
            ka [byte-ptr!]
            kb [byte-ptr!]
            cross-check [integer!]
            out-triples [int-ptr!]
            cap [integer!]
            return: [integer!]
        ]
        
        ; --- DNN --------------------------------------------------------

        cv5_net_load: "cv5_net_load" [
            path-utf8 [c-string!]
            return: [byte-ptr!]
        ]
        cv5_net_free: "cv5_net_free" [
            net [byte-ptr!]
        ]
        cv5_net_input: "cv5_net_input" [
            net [byte-ptr!]
            mat [byte-ptr!]
            width [integer!]
            height [integer!]
            scale [float!]
            mean-b [float!]
            mean-g [float!]
            mean-r [float!]
            swap-rb [integer!]
            return: [integer!]
        ]
        cv5_net_forward: "cv5_net_forward" [
            net [byte-ptr!]
            return: [byte-ptr!]
        ]
        
        ; --- YuNet face detector ---------------------------------------

        cv5_face_new: "cv5_face_new" [
            model-path-utf8 [c-string!]
            score-thresh [float!]
            nms-thresh [float!]
            return: [byte-ptr!]
        ]
        cv5_face_free: "cv5_face_free" [
            fd [byte-ptr!]
        ]
        cv5_face_detect: "cv5_face_detect" [
            fd [byte-ptr!]
            mat [byte-ptr!]
            return: [byte-ptr!]
        ]
        
        ; --- Test LDCI -------------------------------------------------------

        shim_test_add: "shim_test_add" [
            a [integer!]
            b [integer!]
            return: [integer!]
        ]
    ]

]	;--end of import 

fail: func [what [c-string!]] [
    print ["FAIL: " what " | cv5: " cv5_last_error lf]
    ;quit 1    
]

