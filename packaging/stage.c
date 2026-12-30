#include <stdint.h>
#include <stdlib.h>

typedef struct {
    uint64_t blur, cover, previous_blur, previous_cover;
    int64_t last_frame, cover_start, mode_start;
    double time, level, energy, motion, pressure;
    int bars, mode, previous_mode, playing, detail, quality, signal_ready;
    double bands[16], left[64], right[64];
} StageFrame;

extern void *g_object_get_data(void *, const char *);
extern void g_object_set_data_full(void *, const char *, void *, void (*)(void *));
extern void g_object_unref(void *);
extern void *gtk_drawing_area_new(void);

static void drop_frame(void *data)
{
    StageFrame *frame = data;
    if (frame->blur) g_object_unref((void *)(uintptr_t)frame->blur);
    if (frame->cover) g_object_unref((void *)(uintptr_t)frame->cover);
    if (frame->previous_blur) g_object_unref((void *)(uintptr_t)frame->previous_blur);
    if (frame->previous_cover) g_object_unref((void *)(uintptr_t)frame->previous_cover);
    free(frame);
}

void *bf_stage_area(void)
{
    void *area = gtk_drawing_area_new();
    StageFrame *frame = calloc(1, sizeof(*frame));
    if (frame) g_object_set_data_full(area, "bloodfy-stage-frame", frame, drop_frame);
    return area;
}

void *bf_stage_state(void *area)
{
    return g_object_get_data(area, "bloodfy-stage-frame");
}
