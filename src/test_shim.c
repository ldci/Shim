/*
** test_shim.c — C-level smoke test for opencv5c.dll (opencv5-red)
** Checkerboard -> gray -> blur -> Canny -> count, PNG roundtrip, camera probe.
** Exit code: 0 = pass, 1 = fail.
*/

#include <stdio.h>
#include <stdlib.h>
#include "opencv5c.h"

static int fail(const char* what) {
    fprintf(stderr, "FAIL: %s | cv5: %s\n", what, cv5_last_error());
    return 1;
}

int main(void) {
    int w = 320, h = 240, x, y, n1, n2;
    unsigned char* rgb;
    void *m, *gray, *smooth, *edges, *m2, *cap;

    printf("opencv version: %s\n", cv5_version());

    rgb = (unsigned char*)malloc((size_t)(w * h * 3));
    if (!rgb) return fail("malloc");
    for (y = 0; y < h; y++)
        for (x = 0; x < w; x++) {
            unsigned char v = (unsigned char)((((x >> 5) + (y >> 5)) & 1) ? 255 : 32);
            unsigned char* p = rgb + ((size_t)y * w + x) * 3;
            p[0] = v; p[1] = v; p[2] = v;
        }

    m = cv5_mat_new(); gray = cv5_mat_new(); smooth = cv5_mat_new(); edges = cv5_mat_new();
    if (!m || !gray || !smooth || !edges) return fail("mat_new");

    if (!cv5_mat_from_rgb(m, rgb, w, h))               return fail("mat_from_rgb");
    if (!cv5_cvt_color(m, gray, 6))                    return fail("cvt_color BGR2GRAY");
    if (!cv5_gaussian_blur(gray, smooth, 5, 5, 0, 0))  return fail("gaussian_blur");
    if (!cv5_canny(smooth, edges, 50.0, 150.0))        return fail("canny");

    n1 = cv5_count_nonzero(edges);
    printf("canny nonzero: %d (%dx%d)\n", n1, cv5_mat_width(edges), cv5_mat_height(edges));
    if (n1 <= 0) return fail("no edges detected");

    if (!cv5_imwrite("D:\\DevAI\\opencv5-red\\build\\shim-canny.png", edges)) return fail("imwrite");
    m2 = cv5_imread("D:\\DevAI\\opencv5-red\\build\\shim-canny.png", 0);
    if (!m2) return fail("imread");
    n2 = cv5_count_nonzero(m2);
    printf("png roundtrip nonzero: %d\n", n2);
    if (n1 != n2) return fail("roundtrip count mismatch");

    cap = cv5_cap_open(0);
    printf("camera 0: %s\n", cap ? "present" : "absent");
    if (cap) {
        void* frame = cv5_mat_new();
        if (cv5_cap_read(cap, frame))
            printf("frame: %dx%d ch=%d\n",
                cv5_mat_width(frame), cv5_mat_height(frame), cv5_mat_channels(frame));
        else
            printf("frame read failed: %s\n", cv5_last_error());
        cv5_mat_free(frame);
        cv5_cap_free(cap);
    }

    cv5_mat_free(m); cv5_mat_free(gray); cv5_mat_free(smooth); cv5_mat_free(edges); cv5_mat_free(m2);
    free(rgb);
    printf("SHIM TEST PASS\n");
    return 0;
}
