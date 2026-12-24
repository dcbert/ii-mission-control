// Draws the wallpaper: a planet limb at orbital sunrise with an ascent track.
// gcc -O2 -o /tmp/wallpaper tools/wallpaper.c -lm && /tmp/wallpaper 3840 2160 | magick pgm:- assets/wallpaper.png
#include <math.h>
#include <stdio.h>
#include <stdlib.h>

static double rnd(void) { return rand() / (double)RAND_MAX; }

int main(int argc, char **argv) {
    int w = argc > 1 ? atoi(argv[1]) : 3840, h = argc > 2 ? atoi(argv[2]) : 2160;
    double s = w / 3840.0, *px = calloc((size_t)w * h, sizeof *px);
    double cx = w * 0.62, r = 12000 * s, cy = h * 0.72 + r;
    srand(7);

    for (int i = 0; i < 420; i++) {
        int x = rnd() * w, y = rnd() * h * 0.70;
        px[(size_t)y * w + x] += 30 + 150 * pow(rnd(), 4);
    }
    // Ascent track: starts on the limb and bends over towards orbit
    double x0 = w * 0.12, y0 = cy - sqrt(r * r - (x0 - cx) * (x0 - cx));
    double x1 = w * 0.17, y1 = h * 0.40, x2 = w * 1.02, y2 = h * 0.30;
    double marks[] = {0.16, 0.34, 0.52};
    for (int y = 0; y < h; y++)
        for (int x = 0; x < w; x++) {
            double *p = &px[(size_t)y * w + x];
            double d = hypot(x - cx, y - cy) - r;
            double along = exp(-pow((x - cx) / (w * 0.34), 2));
            double ground = 26 * along * exp(fmin(d, 0) / (26 * s)), above = fmax(d, 0);
            double sky = *p + along * (215 * exp(-above / (3.2 * s)) + 74 * exp(-above / (34 * s)) + 22 * exp(-above / (190 * s)));
            double cover = fmin(1, fmax(0, d + 0.5)); // share of the pixel above the edge
            *p = ground * (1 - cover) + sky * cover;
        }
    for (int i = 0; i <= 60000; i++) {
        double t = i / 60000.0, u = 1 - t;
        double x = u * u * x0 + 2 * u * t * x1 + t * t * x2, y = u * u * y0 + 2 * u * t * y1 + t * t * y2;
        double level = 120 * (1 - 0.75 * t);
        int ix = floor(x), iy = floor(y);
        for (int j = 0; j < 2; j++) {
            int yy = iy + j;
            if (ix < 0 || ix >= w || yy < 0 || yy >= h) continue;
            double c = level * (j ? y - iy : 1 - (y - iy)), *p = &px[(size_t)yy * w + ix];
            if (*p < c) *p = c;
        }
    }
    for (int m = 0; m < 3; m++) {
        double t = marks[m], u = 1 - t, mr = 9 * s;
        double x = u * u * x0 + 2 * u * t * x1 + t * t * x2, y = u * u * y0 + 2 * u * t * y1 + t * t * y2;
        for (int yy = y - 14; yy <= y + 14; yy++)
            for (int xx = x - 14; xx <= x + 14; xx++) {
                if (xx < 0 || xx >= w || yy < 0 || yy >= h) continue;
                double d = hypot(xx - x, yy - y), *p = &px[(size_t)yy * w + xx];
                double ring = 1.6 * s - fabs(d - mr);
                if (d < mr) *p = 0;
                if (ring > 0) *p = 210 * fmin(1, ring);
            }
    }
    printf("P5\n%d %d\n255\n", w, h);
    for (size_t i = 0; i < (size_t)w * h; i++) {
        double v = px[i];
        if (v > 0.3) v += rnd() - 0.5; // dither, hides banding in the glow
        putchar(v < 0 ? 0 : v > 255 ? 255 : (int)(v + 0.5));
    }
    return 0;
}
