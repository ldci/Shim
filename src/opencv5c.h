/*
** opencv5c.h — C ABI over OpenCV 5 for Red/System (opencv5-red)
**
** Conventions:
**   - all functions are __cdecl, exported undecorated
**   - handles (cv::Mat*, cv::VideoCapture*) are opaque void*
**   - int-returning functions: 1 = success, 0 = failure (never bool)
**   - on failure, cv5_last_error() returns the message (single-threaded client)
**   - image byte exchange is packed RGB24 (Red image! friendly); mats stay BGR inside
**   - paths are UTF-8, decoded to wide chars internally (imdecode/imencode based I/O)
*/

#ifndef OPENCV5C_H
#define OPENCV5C_H

#ifdef _WIN32
  #ifdef CV5_BUILD
    #define CV5_API __declspec(dllexport)
  #else
    #define CV5_API __declspec(dllimport)
  #endif
#else
  #define CV5_API
#endif

#ifdef __cplusplus
extern "C" {
#endif

/* cv::Mat type codes (subset) */
#define CV5_8UC1	0
#define CV5_8UC3	16

CV5_API const char* cv5_version(void);
CV5_API const char* cv5_last_error(void);

/* --- Mat ------------------------------------------------------------- */
CV5_API void* cv5_mat_new(void);
CV5_API void* cv5_mat_create(int width, int height, int cvtype);
CV5_API void  cv5_mat_free(void* m);
CV5_API int   cv5_mat_width(void* m);
CV5_API int   cv5_mat_height(void* m);
CV5_API int   cv5_mat_channels(void* m);
CV5_API int   cv5_mat_type(void* m);
CV5_API int   cv5_mat_empty(void* m);

/* RGB24 exchange with the host (dst_size in bytes, must be >= w*h*3) */
CV5_API int   cv5_mat_copy_rgb(void* m, unsigned char* dst, int dst_size);
CV5_API int   cv5_mat_from_rgb(void* m, const unsigned char* src, int width, int height);

/* --- imgcodecs -------------------------------------------------------- */
CV5_API void* cv5_imread(const char* path_utf8, int flags);
CV5_API int   cv5_imwrite(const char* path_utf8, void* m);

/* --- imgproc ---------------------------------------------------------- */
CV5_API int   cv5_cvt_color(void* src, void* dst, int code);
CV5_API int   cv5_gaussian_blur(void* src, void* dst, int ksize_w, int ksize_h, double sigma_x, double sigma_y);
CV5_API int   cv5_canny(void* src, void* dst, double threshold1, double threshold2);
CV5_API int   cv5_resize(void* src, void* dst, int width, int height, int interpolation);
CV5_API int   cv5_flip(void* src, void* dst, int flip_code);
CV5_API int   cv5_count_nonzero(void* m);          /* single-channel; -1 on error */

CV5_API int   cv5_threshold(void* src, void* dst, double thresh, double maxval, int ttype, double* out1);
CV5_API int   cv5_median_blur(void* src, void* dst, int ksize);
CV5_API int   cv5_sobel(void* src, void* dst, int dx, int dy, int ksize);
CV5_API int   cv5_laplacian(void* src, void* dst, int ksize);
CV5_API int   cv5_equalize_hist(void* src, void* dst);
CV5_API int   cv5_morphology(void* src, void* dst, int op, int shape, int kw, int kh, int iterations);
CV5_API int   cv5_absdiff(void* a, void* b, void* dst);
CV5_API int   cv5_add_weighted(void* a, double alpha, void* b, double beta, double gamma, void* dst);
CV5_API int   cv5_mean(void* m, double* out4);

CV5_API int   cv5_rotation_matrix(double cx, double cy, double angle, double scale, double* out6);
CV5_API int   cv5_warp_affine(void* src, void* dst, const double* m6, int width, int height, int interpolation);

CV5_API int   cv5_match_template(void* img, void* templ, void* result, int method);
CV5_API int   cv5_min_max_loc(void* m, double* vals2, int* locs4);   /* vals2: min,max — locs4: minx,miny,maxx,maxy */

/* --- contours ---------------------------------------------------------- */
/* opaque contour-set handle; idx is 0-based */
CV5_API void*  cv5_find_contours(void* m, int mode, int method);
CV5_API int    cv5_contours_size(void* cset);
CV5_API int    cv5_contour_npoints(void* cset, int idx);
CV5_API int    cv5_contour_points(void* cset, int idx, int* xy, int cap);  /* writes n*2 ints; n or -1 */
CV5_API double cv5_contour_area(void* cset, int idx);
CV5_API int    cv5_contour_bbox(void* cset, int idx, int* xywh4);
CV5_API void   cv5_contours_free(void* cset);

/* --- videoio ---------------------------------------------------------- */
CV5_API void* cv5_cap_open(int index);
CV5_API void* cv5_cap_open_file(const char* path_utf8);
CV5_API int   cv5_cap_read(void* cap, void* m);
CV5_API double cv5_cap_get(void* cap, int prop);
CV5_API int   cv5_cap_set(void* cap, int prop, double value);
CV5_API void  cv5_cap_free(void* cap);

/* fourcc4 is a 4-char code, e.g. "MJPG" (with .avi — the always-available built-in writer) */
CV5_API void* cv5_writer_open(const char* path_utf8, const char* fourcc4, double fps, int width, int height);
CV5_API int   cv5_writer_write(void* w, void* m);
CV5_API void  cv5_writer_free(void* w);

/* --- features: ORB keypoints + descriptor matching -------------------- */
/* kpset = keypoints + descriptors of one image; idx is 0-based */
CV5_API void* cv5_orb_new(int nfeatures);
CV5_API void  cv5_orb_free(void* orb);
CV5_API void* cv5_orb_detect(void* orb, void* m);       /* -> kpset or NULL */
CV5_API int   cv5_kpset_size(void* k);
CV5_API int   cv5_kp_get(void* k, int idx, double* out5);  /* x,y,size,angle,response */
CV5_API void  cv5_kpset_free(void* k);
/* brute-force Hamming match; writes (query,train,distance) int triples */
CV5_API int   cv5_match_hamming(void* ka, void* kb, int cross_check, int* out_triples, int cap);

/* --- dnn: minimal ONNX inference --------------------------------------- */
CV5_API void*  cv5_net_load(const char* path_utf8);
CV5_API void   cv5_net_free(void* net);
CV5_API int    cv5_net_input(void* net, void* m, int w, int h, double scale, double mean_b, double mean_g, double mean_r, int swap_rb);
CV5_API void*  cv5_net_forward(void* net);              /* -> new mat (first output) */
/* --- objdetect: YuNet face detector ------------------------------------ */
CV5_API void*  cv5_face_new(const char* model_path_utf8, double score_thresh, double nms_thresh);
CV5_API void   cv5_face_free(void* fd);
CV5_API void*  cv5_face_detect(void* fd, void* m);   /* -> Nx15 CV_32F mat */

CV5_API int    cv5_mat_dims(void* m);
CV5_API int    cv5_mat_dim(void* m, int i);
CV5_API int    cv5_mat_total(void* m);
CV5_API double cv5_mat_f32_at(void* m, int idx);        /* CV_32F flat read */

#ifdef __cplusplus
}
#endif

#endif /* OPENCV5C_H */
