#ifndef CQUIRC_H
#define CQUIRC_H

#include "../quirc/lib/quirc.h"

#ifdef __cplusplus
extern "C" {
#endif

// Helper functions to access C struct members that Swift can't import directly
void quirc_get_payload(const struct quirc_data *data, uint8_t *buffer, int max_len);
int quirc_get_payload_len(const struct quirc_data *data);
void quirc_get_corner(const struct quirc_code *code, int index, int *x, int *y);

#ifdef __cplusplus
}
#endif

#endif /* CQUIRC_H */
