#include "include/CQuirc.h"

// Helper function to access payload data from quirc_data struct
void quirc_get_payload(const struct quirc_data *data, uint8_t *buffer, int max_len) {
    int len = data->payload_len;
    if (len > max_len) {
        len = max_len;
    }
    for (int i = 0; i < len; i++) {
        buffer[i] = data->payload[i];
    }
}

// Helper function to get payload length
int quirc_get_payload_len(const struct quirc_data *data) {
    return data->payload_len;
}

// Helper function to access corner points
void quirc_get_corner(const struct quirc_code *code, int index, int *x, int *y) {
    if (index >= 0 && index < 4) {
        *x = code->corners[index].x;
        *y = code->corners[index].y;
    }
}
