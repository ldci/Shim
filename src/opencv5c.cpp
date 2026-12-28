/*
** opencv5c.cpp — C ABI shim over OpenCV 5 for Red/System (opencv5-red)
**
** macOS version: file paths are passed as UTF-8 byte strings.
** Every export catches C++ exceptions at the boundary; nothing may unwind
** across the C ABI into Red.
** Adapted to macOS-ARM64.
*/

#include <opencv2/core.hpp>
#include <opencv2/imgproc.hpp>
#include <opencv2/geometry/2d.hpp>   /* OpenCV 5: boundingRect & co moved out of imgproc */
#include <opencv2/imgcodecs.hpp>
#include <opencv2/videoio.hpp>
#include <opencv2/features.hpp>      /* OpenCV 5: features2d renamed to features */
#include <opencv2/dnn.hpp>
#include <opencv2/objdetect/face.hpp>
#include <opencv2/core/utility.hpp> /*LDCI*/

#include <cstring>
#include <fstream>
#include <iterator>
#include <string>
#include <vector>




#define CV5_BUILD
#include "opencv5c.h"

static char g_err[2048];

static void set_err(const char* msg) {
    strncpy(g_err, msg, sizeof(g_err) - 1);
    g_err[sizeof(g_err) - 1] = 0;
}

#define CV5_TRY try {
#define CV5_CATCH(fail) \
    } catch (const std::exception& e) { set_err(e.what()); return fail; } \
      catch (...) { set_err("unknown C++ exception"); return fail; }
#define CV5_CATCH_VOID \
    } catch (const std::exception& e) { set_err(e.what()); } \
      catch (...) { set_err("unknown C++ exception"); }

static cv::Mat* M(void* h)          { return static_cast<cv::Mat*>(h); }
static cv::VideoCapture* C(void* h) { return static_cast<cv::VideoCapture*>(h); }

extern "C" {

CV5_API const char* cv5_version(void)    { return CV_VERSION; }
CV5_API const char* cv5_last_error(void) { return g_err; }

/* --- Mat ------------------------------------------------------------- */

CV5_API void* cv5_mat_new(void) {
    CV5_TRY
        return new cv::Mat();
    CV5_CATCH(nullptr)
}

CV5_API void* cv5_mat_create(int width, int height, int cvtype) {
    CV5_TRY
        return new cv::Mat(height, width, cvtype, cv::Scalar::all(0));
    CV5_CATCH(nullptr)
}

CV5_API void cv5_mat_free(void* m) {
    CV5_TRY
        delete M(m);
    CV5_CATCH_VOID
}

CV5_API int cv5_mat_width(void* m)    { return m ? M(m)->cols : 0; }
CV5_API int cv5_mat_height(void* m)   { return m ? M(m)->rows : 0; }
CV5_API int cv5_mat_channels(void* m) { return m ? M(m)->channels() : 0; }
CV5_API int cv5_mat_type(void* m)     { return m ? M(m)->type() : -1; }
CV5_API int cv5_mat_empty(void* m)    { return (m && !M(m)->empty()) ? 0 : 1; }

CV5_API int cv5_mat_copy_rgb(void* m, unsigned char* dst, int dst_size) {
    CV5_TRY
        cv::Mat* src = M(m);
        if (!src || src->empty()) {
            set_err("copy_rgb: empty mat");
            return 0;
        }
        if (src->depth() != CV_8U) {
            set_err("copy_rgb: mat is not 8-bit");
            return 0;
        }

        cv::Mat rgb;
        switch (src->channels()) {
        case 1: cv::cvtColor(*src, rgb, cv::COLOR_GRAY2RGB); break;
        case 3: cv::cvtColor(*src, rgb, cv::COLOR_BGR2RGB);  break;
        case 4: cv::cvtColor(*src, rgb, cv::COLOR_BGRA2RGB); break;
        default:
            set_err("copy_rgb: unsupported channel count");
            return 0;
        }

        int need = rgb.cols * rgb.rows * 3;
        if (!dst || dst_size < need) {
            set_err("copy_rgb: destination buffer too small or null");
            return 0;
        }

        if (rgb.isContinuous()) {
            memcpy(dst, rgb.data, (size_t)need);
        } else {
            for (int y = 0; y < rgb.rows; y++)
                memcpy(dst + (size_t)y * rgb.cols * 3,
                       rgb.ptr(y),
                       (size_t)rgb.cols * 3);
        }
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_mat_from_rgb(void* m, const unsigned char* src, int width, int height) {
    CV5_TRY
        if (!m || !src || width <= 0 || height <= 0) {
            set_err("from_rgb: bad arguments");
            return 0;
        }
        cv::Mat tmp(height, width, CV_8UC3, const_cast<unsigned char*>(src));
        cv::cvtColor(tmp, *M(m), cv::COLOR_RGB2BGR);   /* deep-copies out of tmp */
        return 1;
    CV5_CATCH(0)
}

/* --- imgcodecs -------------------------------------------------------- */

CV5_API void* cv5_imread(const char* path_utf8, int flags) {
    CV5_TRY
        if (!path_utf8) {
            set_err("imread: null path");
            return nullptr;
        }

        std::ifstream f(path_utf8, std::ios::binary);
        if (!f) {
            set_err("imread: cannot open file");
            return nullptr;
        }

        std::vector<uchar> buf(
            (std::istreambuf_iterator<char>(f)),
            std::istreambuf_iterator<char>());

        if (buf.empty()) {
            set_err("imread: empty file");
            return nullptr;
        }

        cv::Mat img = cv::imdecode(buf, flags);
        if (img.empty()) {
            set_err("imread: decode failed");
            return nullptr;
        }
        return new cv::Mat(std::move(img));
    CV5_CATCH(nullptr)
}

CV5_API int cv5_imwrite(const char* path_utf8, void* m) {
    CV5_TRY
        if (!path_utf8) {
            set_err("imwrite: null path");
            return 0;
        }
        if (!m || M(m)->empty()) {
            set_err("imwrite: empty mat");
            return 0;
        }

        const char* dot = strrchr(path_utf8, '.');
        if (!dot) {
            set_err("imwrite: path has no extension");
            return 0;
        }

        std::vector<uchar> buf;
        if (!cv::imencode(dot, *M(m), buf)) {
            set_err("imwrite: encode failed");
            return 0;
        }

        std::ofstream f(path_utf8, std::ios::binary);
        if (!f) {
            set_err("imwrite: cannot create file");
            return 0;
        }

        f.write(reinterpret_cast<const char*>(buf.data()),
                (std::streamsize)buf.size());
        return f.good() ? 1 : 0;
    CV5_CATCH(0)
}

/* --- imgproc ---------------------------------------------------------- */

CV5_API int cv5_cvt_color(void* src, void* dst, int code) {
    CV5_TRY
        cv::cvtColor(*M(src), *M(dst), code);
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_gaussian_blur(
    void* src, void* dst,
    int ksize_w, int ksize_h,
    double sigma_x, double sigma_y
) {
    CV5_TRY
        cv::GaussianBlur(
            *M(src), *M(dst),
            cv::Size(ksize_w, ksize_h),
            sigma_x, sigma_y);
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_canny(void* src, void* dst, double threshold1, double threshold2) {
    CV5_TRY
        cv::Canny(*M(src), *M(dst), threshold1, threshold2);
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_resize(
    void* src, void* dst,
    int width, int height, int interpolation
) {
    CV5_TRY
        cv::resize(
            *M(src), *M(dst),
            cv::Size(width, height),
            0.0, 0.0, interpolation);
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_flip(void* src, void* dst, int flip_code) {
    CV5_TRY
        cv::flip(*M(src), *M(dst), flip_code);
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_count_nonzero(void* m) {
    CV5_TRY
        if (!m || M(m)->empty()) {
            set_err("count_nonzero: empty mat");
            return -1;
        }
        if (M(m)->channels() != 1) {
            set_err("count_nonzero: mat is not single-channel");
            return -1;
        }
        return (int)cv::countNonZero(*M(m));
    CV5_CATCH(-1)
}

CV5_API int cv5_threshold(
    void* src, void* dst,
    double thresh, double maxval,
    int ttype, double* out1
) {
    CV5_TRY
        double t = cv::threshold(*M(src), *M(dst), thresh, maxval, ttype);
        if (out1) *out1 = t;
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_median_blur(void* src, void* dst, int ksize) {
    CV5_TRY
        cv::medianBlur(*M(src), *M(dst), ksize);
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_sobel(void* src, void* dst, int dx, int dy, int ksize) {
    CV5_TRY
        cv::Sobel(*M(src), *M(dst), CV_8U, dx, dy, ksize);
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_laplacian(void* src, void* dst, int ksize) {
    CV5_TRY
        cv::Laplacian(*M(src), *M(dst), CV_8U, ksize);
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_equalize_hist(void* src, void* dst) {
    CV5_TRY
        cv::equalizeHist(*M(src), *M(dst));
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_morphology(
    void* src, void* dst,
    int op, int shape, int kw, int kh, int iterations
) {
    CV5_TRY
        cv::Mat elem = cv::getStructuringElement(shape, cv::Size(kw, kh));
        cv::morphologyEx(
            *M(src), *M(dst), op, elem,
            cv::Point(-1, -1), iterations);
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_absdiff(void* a, void* b, void* dst) {
    CV5_TRY
        cv::absdiff(*M(a), *M(b), *M(dst));
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_add_weighted(
    void* a, double alpha,
    void* b, double beta,
    double gamma, void* dst
) {
    CV5_TRY
        cv::addWeighted(*M(a), alpha, *M(b), beta, gamma, *M(dst));
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_mean(void* m, double* out4) {
    CV5_TRY
        if (!m || !out4) {
            set_err("mean: bad arguments");
            return 0;
        }

        cv::Scalar s = cv::mean(*M(m));
        for (int i = 0; i < 4; i++) out4[i] = s[i];
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_rotation_matrix(
    double cx, double cy,
    double angle, double scale,
    double* out6
) {
    CV5_TRY
        if (!out6) {
            set_err("rotation_matrix: null output");
            return 0;
        }

        cv::Mat r = cv::getRotationMatrix2D(
            cv::Point2f((float)cx, (float)cy), angle, scale);
        const double* p = r.ptr<double>(0);
        for (int i = 0; i < 6; i++) out6[i] = p[i];
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_warp_affine(
    void* src, void* dst,
    const double* m6,
    int width, int height, int interpolation
) {
    CV5_TRY
        if (!m6) {
            set_err("warp_affine: null matrix");
            return 0;
        }

        cv::Mat xf(2, 3, CV_64F, const_cast<double*>(m6));
        cv::warpAffine(
            *M(src), *M(dst), xf,
            cv::Size(width, height), interpolation);
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_match_template(void* img, void* templ, void* result, int method) {
    CV5_TRY
        cv::matchTemplate(*M(img), *M(templ), *M(result), method);
        return 1;
    CV5_CATCH(0)
}

CV5_API int cv5_min_max_loc(void* m, double* vals2, int* locs4) {
    CV5_TRY
        if (!m || !vals2 || !locs4) {
            set_err("min_max_loc: bad arguments");
            return 0;
        }

        double mn, mx;
        cv::Point pmn, pmx;
        cv::minMaxLoc(*M(m), &mn, &mx, &pmn, &pmx);

        vals2[0] = mn;
        vals2[1] = mx;
        locs4[0] = pmn.x;
        locs4[1] = pmn.y;
        locs4[2] = pmx.x;
        locs4[3] = pmx.y;
        return 1;
    CV5_CATCH(0)
}

/* --- contours --------------------------------------------------------- */

struct CSet {
    std::vector<std::vector<cv::Point>> cs;
};

static CSet* S(void* h) { return static_cast<CSet*>(h); }

CV5_API void* cv5_find_contours(void* m, int mode, int method) {
    CV5_TRY
        if (!m || M(m)->empty()) {
            set_err("find_contours: empty mat");
            return nullptr;
        }

        CSet* set = new CSet();
        cv::findContours(*M(m), set->cs, mode, method);
        return set;
    CV5_CATCH(nullptr)
}

CV5_API int cv5_contours_size(void* cset) {
    return cset ? (int)S(cset)->cs.size() : 0;
}

CV5_API int cv5_contour_npoints(void* cset, int idx) {
    if (!cset || idx < 0 || idx >= (int)S(cset)->cs.size()) return -1;
    return (int)S(cset)->cs[(size_t)idx].size();
}

CV5_API int cv5_contour_points(void* cset, int idx, int* xy, int cap) {
    CV5_TRY
        if (!cset || !xy || idx < 0 || idx >= (int)S(cset)->cs.size()) {
            set_err("contour_points: bad arguments");
            return -1;
        }

        const std::vector<cv::Point>& c = S(cset)->cs[(size_t)idx];
        int n = (int)c.size();
        if (cap < n * 2) {
            set_err("contour_points: buffer too small");
            return -1;
        }

        for (int i = 0; i < n; i++) {
            xy[i * 2]     = c[(size_t)i].x;
            xy[i * 2 + 1] = c[(size_t)i].y;
        }
        return n;
    CV5_CATCH(-1)
}

CV5_API double cv5_contour_area(void* cset, int idx) {
    CV5_TRY
        if (!cset || idx < 0 || idx >= (int)S(cset)->cs.size()) {
            set_err("contour_area: bad index");
            return -1.0;
        }
        return cv::contourArea(S(cset)->cs[(size_t)idx]);
    CV5_CATCH(-1.0)
}

CV5_API int cv5_contour_bbox(void* cset, int idx, int* xywh4) {
    CV5_TRY
        if (!cset || !xywh4 || idx < 0 || idx >= (int)S(cset)->cs.size()) {
            set_err("contour_bbox: bad arguments");
            return 0;
        }

        cv::Rect r = cv::boundingRect(S(cset)->cs[(size_t)idx]);
        xywh4[0] = r.x;
        xywh4[1] = r.y;
        xywh4[2] = r.width;
        xywh4[3] = r.height;
        return 1;
    CV5_CATCH(0)
}

CV5_API void cv5_contours_free(void* cset) {
    CV5_TRY
        delete S(cset);
    CV5_CATCH_VOID
}

/* --- videoio ---------------------------------------------------------- */

CV5_API void* cv5_cap_open(int index) {
    CV5_TRY
        cv::VideoCapture* cap = new cv::VideoCapture(index, cv::CAP_ANY);
        if (!cap->isOpened()) {
            delete cap;
            set_err("cap_open: cannot open device");
            return nullptr;
        }
        return cap;
    CV5_CATCH(nullptr)
}

CV5_API void* cv5_cap_open_file(const char* path_utf8) {
    CV5_TRY
        if (!path_utf8) {
            set_err("cap_open_file: null path");
            return nullptr;
        }

        cv::VideoCapture* cap = new cv::VideoCapture(path_utf8, cv::CAP_ANY);
        if (!cap->isOpened()) {
            delete cap;
            set_err("cap_open_file: cannot open file");
            return nullptr;
        }
        return cap;
    CV5_CATCH(nullptr)
}

CV5_API int cv5_cap_read(void* cap, void* m) {
    CV5_TRY
        if (!cap || !m) {
            set_err("cap_read: bad arguments");
            return 0;
        }
        if (!C(cap)->read(*M(m))) {
            set_err("cap_read: no frame");
            return 0;
        }
        return M(m)->empty() ? 0 : 1;
    CV5_CATCH(0)
}

CV5_API double cv5_cap_get(void* cap, int prop) {
    CV5_TRY
        return cap ? C(cap)->get(prop) : 0.0;
    CV5_CATCH(0.0)
}

CV5_API int cv5_cap_set(void* cap, int prop, double value) {
    CV5_TRY
        return (cap && C(cap)->set(prop, value)) ? 1 : 0;
    CV5_CATCH(0)
}

CV5_API void cv5_cap_free(void* cap) {
    CV5_TRY
        delete C(cap);
    CV5_CATCH_VOID
}

static cv::VideoWriter* W(void* h) {
    return static_cast<cv::VideoWriter*>(h);
}

CV5_API void* cv5_writer_open(
    const char* path_utf8, const char* fourcc4,
    double fps, int width, int height
) {
    CV5_TRY
        if (!path_utf8 || !fourcc4 || strlen(fourcc4) < 4) {
            set_err("writer_open: bad arguments");
            return nullptr;
        }

        int fcc = cv::VideoWriter::fourcc(
            fourcc4[0], fourcc4[1], fourcc4[2], fourcc4[3]);

        /* MJPG uses the built-in MotionJPEG writer. */
        int api = (strncmp(fourcc4, "MJPG", 4) == 0)
            ? cv::CAP_OPENCV_MJPEG
            : cv::CAP_ANY;

        cv::VideoWriter* wr = new cv::VideoWriter(
            path_utf8, api, fcc, fps,
            cv::Size(width, height), true);

        if (!wr->isOpened()) {
            delete wr;
            set_err("writer_open: cannot open writer (codec/container unsupported?)");
            return nullptr;
        }
        return wr;
    CV5_CATCH(nullptr)
}

CV5_API int cv5_writer_write(void* w, void* m) {
    CV5_TRY
        if (!w || !m || M(m)->empty()) {
            set_err("writer_write: bad arguments");
            return 0;
        }
        W(w)->write(*M(m));
        return 1;
    CV5_CATCH(0)
}

CV5_API void cv5_writer_free(void* w) {
    CV5_TRY
        delete W(w);   /* releases + finalizes the container */
    CV5_CATCH_VOID
}

/* --- features: ORB keypoints + descriptor matching ------------------- */

struct KPSet {
    std::vector<cv::KeyPoint> kps;
    cv::Mat desc;
};

static KPSet* K(void* h) {
    return static_cast<KPSet*>(h);
}

static cv::Ptr<cv::ORB>* O(void* h) {
    return static_cast<cv::Ptr<cv::ORB>*>(h);
}

CV5_API void* cv5_orb_new(int nfeatures) {
    CV5_TRY
        return new cv::Ptr<cv::ORB>(cv::ORB::create(nfeatures));
    CV5_CATCH(nullptr)
}

CV5_API void cv5_orb_free(void* orb) {
    CV5_TRY
        delete O(orb);
    CV5_CATCH_VOID
}

CV5_API void* cv5_orb_detect(void* orb, void* m) {
    CV5_TRY
        if (!orb || !m || M(m)->empty()) {
            set_err("orb_detect: bad arguments");
            return nullptr;
        }

        cv::Mat gray;
        if (M(m)->channels() == 1) {
            gray = *M(m);
        } else {
            cv::cvtColor(
                *M(m), gray,
                M(m)->channels() == 4
                    ? cv::COLOR_BGRA2GRAY
                    : cv::COLOR_BGR2GRAY);
        }

        KPSet* set = new KPSet();
        (*O(orb))->detectAndCompute(
            gray, cv::noArray(), set->kps, set->desc);
        return set;
    CV5_CATCH(nullptr)
}

CV5_API int cv5_kpset_size(void* k) {
    return k ? (int)K(k)->kps.size() : 0;
}

CV5_API int cv5_kp_get(void* k, int idx, double* out5) {
    CV5_TRY
        if (!k || !out5 || idx < 0 || idx >= (int)K(k)->kps.size()) {
            set_err("kp_get: bad arguments");
            return 0;
        }

        const cv::KeyPoint& p = K(k)->kps[(size_t)idx];
        out5[0] = p.pt.x;
        out5[1] = p.pt.y;
        out5[2] = p.size;
        out5[3] = p.angle;
        out5[4] = p.response;
        return 1;
    CV5_CATCH(0)
}

CV5_API void cv5_kpset_free(void* k) {
    CV5_TRY
        delete K(k);
    CV5_CATCH_VOID
}

CV5_API int cv5_match_hamming(
    void* ka, void* kb, int cross_check,
    int* out_triples, int cap
) {
    CV5_TRY
        if (!ka || !kb || !out_triples) {
            set_err("match_hamming: bad arguments");
            return -1;
        }
        if (K(ka)->desc.empty() || K(kb)->desc.empty()) return 0;

        cv::BFMatcher matcher(cv::NORM_HAMMING, cross_check != 0);
        std::vector<cv::DMatch> ms;
        matcher.match(K(ka)->desc, K(kb)->desc, ms);

        int n = (int)ms.size();
        if (cap < n * 3) {
            set_err("match_hamming: buffer too small");
            return -1;
        }

        for (int i = 0; i < n; i++) {
            out_triples[i * 3]     = ms[(size_t)i].queryIdx;
            out_triples[i * 3 + 1] = ms[(size_t)i].trainIdx;
            out_triples[i * 3 + 2] = (int)ms[(size_t)i].distance;
        }
        return n;
    CV5_CATCH(-1)
}

/* --- dnn: minimal ONNX inference ------------------------------------- */

static cv::dnn::Net* N(void* h) {
    return static_cast<cv::dnn::Net*>(h);
}

CV5_API void* cv5_net_load(const char* path_utf8) {
    CV5_TRY
        if (!path_utf8) {
            set_err("net_load: null path");
            return nullptr;
        }

        cv::dnn::Net net = cv::dnn::readNet(path_utf8);
        if (net.empty()) {
            set_err("net_load: empty network");
            return nullptr;
        }
        return new cv::dnn::Net(std::move(net));
    CV5_CATCH(nullptr)
}

CV5_API void cv5_net_free(void* net) {
    CV5_TRY
        delete N(net);
    CV5_CATCH_VOID
}

CV5_API int cv5_net_input(
    void* net, void* m,
    int w, int h, double scale,
    double mean_b, double mean_g, double mean_r,
    int swap_rb
) {
    CV5_TRY
        if (!net || !m || M(m)->empty()) {
            set_err("net_input: bad arguments");
            return 0;
        }

        cv::Mat blob;
        cv::dnn::blobFromImage(
            *M(m), blob, scale, cv::Size(w, h),
            cv::Scalar(mean_b, mean_g, mean_r),
            swap_rb != 0, false);
        N(net)->setInput(blob);
        return 1;
    CV5_CATCH(0)
}

CV5_API void* cv5_net_forward(void* net) {
    CV5_TRY
        if (!net) {
            set_err("net_forward: null network");
            return nullptr;
        }
        cv::Mat out = N(net)->forward();
        return new cv::Mat(std::move(out));
    CV5_CATCH(nullptr)
}

CV5_API int cv5_mat_dims(void* m) {
    return m ? M(m)->dims : 0;
}

CV5_API int cv5_mat_dim(void* m, int i) {
    if (!m || i < 0 || i >= M(m)->dims) return -1;
    return M(m)->size[i];
}

CV5_API int cv5_mat_total(void* m) {
    return m ? (int)M(m)->total() : 0;
}

/* --- objdetect: YuNet face detector ---------------------------------- */

static cv::Ptr<cv::FaceDetectorYN>* FD(void* h) {
    return static_cast<cv::Ptr<cv::FaceDetectorYN>*>(h);
}

CV5_API void* cv5_face_new(
    const char* model_path_utf8,
    double score_thresh, double nms_thresh
) {
    CV5_TRY
        if (!model_path_utf8) {
            set_err("face_new: null model path");
            return nullptr;
        }

        cv::Ptr<cv::FaceDetectorYN> fd =
            cv::FaceDetectorYN::create(
                model_path_utf8, "", cv::Size(320, 320),
                (float)score_thresh, (float)nms_thresh, 5000);

        if (fd.empty()) {
            set_err("face_new: create failed");
            return nullptr;
        }
        return new cv::Ptr<cv::FaceDetectorYN>(fd);
    CV5_CATCH(nullptr)
}

CV5_API void cv5_face_free(void* fd) {
    CV5_TRY
        delete FD(fd);
    CV5_CATCH_VOID
}

/* result: Nx15 CV_32F mat — x,y,w,h, 5 landmark points (x,y), score */
CV5_API void* cv5_face_detect(void* fd, void* m) {
    CV5_TRY
        if (!fd || !m || M(m)->empty()) {
            set_err("face_detect: bad arguments");
            return nullptr;
        }

        (*FD(fd))->setInputSize(M(m)->size());
        cv::Mat faces;
        (*FD(fd))->detect(*M(m), faces);
        return new cv::Mat(std::move(faces));   /* may have 0 rows */
    CV5_CATCH(nullptr)
}

CV5_API double cv5_mat_f32_at(void* m, int idx) {
    CV5_TRY
        if (!m || M(m)->depth() != CV_32F ||
            idx < 0 || idx >= (int)M(m)->total()) {
            set_err("mat_f32_at: bad arguments");
            return 0.0;
        }
        return (double)((const float*)M(m)->data)[idx];
    CV5_CATCH(0.0)
}

} /* extern "C" */

/* tests LDCI */

extern "C" int shim_test_add(int a, int b) {
    return a + b;
}



