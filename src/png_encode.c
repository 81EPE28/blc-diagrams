#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <zlib.h>

static uint32_t crc_table[256];

static void init_crc(void) {
  for (uint32_t n = 0; n < 256; n++) {
    uint32_t c = n;
    for (int k = 0; k < 8; k++)
      c = (c & 1) ? (0xedb88320u ^ (c >> 1)) : (c >> 1);
    crc_table[n] = c;
  }
}

static uint32_t png_crc(const uint8_t *buf, size_t len) {
  uint32_t c = 0xffffffffu;
  for (size_t i = 0; i < len; i++)
    c = crc_table[(c ^ buf[i]) & 0xffu] ^ (c >> 8);
  return c ^ 0xffffffffu;
}

static void write_be32(FILE *out, uint32_t v) {
  uint8_t b[4] = {
    (uint8_t)(v >> 24), (uint8_t)(v >> 16),
    (uint8_t)(v >> 8),  (uint8_t)v
  };
  fwrite(b, 1, 4, out);
}

static void write_chunk(FILE *out, const char type[4], const uint8_t *data, size_t len) {
  write_be32(out, (uint32_t)len);
  fwrite(type, 1, 4, out);
  if (len > 0) fwrite(data, 1, len, out);
  uint8_t *buf = malloc(len + 4);
  if (!buf) { perror("malloc"); exit(1); }
  memcpy(buf, type, 4);
  if (len > 0) memcpy(buf + 4, data, len);
  write_be32(out, png_crc(buf, len + 4));
  free(buf);
}

static int write_png(const char *path, uint32_t w, uint32_t h, const uint8_t *bits) {
  size_t row_bytes = (size_t)w + 1;
  size_t raw_len = row_bytes * (size_t)h;
  uint8_t *raw = malloc(raw_len);
  if (!raw) return 1;
  for (uint32_t y = 0; y < h; y++) {
    raw[y * row_bytes] = 0;
    for (uint32_t x = 0; x < w; x++)
      raw[y * row_bytes + 1 + x] = bits[y * w + x] ? 0 : 255;
  }
  uLongf comp_bound = compressBound((uLong)raw_len);
  uint8_t *comp = malloc(comp_bound);
  uLongf comp_len = comp_bound;
  if (!comp || compress2(comp, &comp_len, raw, (uLong)raw_len, Z_BEST_COMPRESSION) != Z_OK) {
    free(raw); free(comp);
    return 1;
  }
  FILE *out = fopen(path, "wb");
  if (!out) { free(raw); free(comp); return 1; }

  init_crc();
  static const uint8_t sig[8] = {137, 80, 78, 71, 13, 10, 26, 10};
  fwrite(sig, 1, 8, out);

  uint8_t ihdr[13] = {
    (uint8_t)(w >> 24), (uint8_t)(w >> 16), (uint8_t)(w >> 8), (uint8_t)w,
    (uint8_t)(h >> 24), (uint8_t)(h >> 16), (uint8_t)(h >> 8), (uint8_t)h,
    8, 0, 0, 0, 0
  };
  write_chunk(out, "IHDR", ihdr, sizeof ihdr);
  write_chunk(out, "IDAT", comp, (size_t)comp_len);
  write_chunk(out, "IEND", NULL, 0);

  fclose(out);
  free(raw);
  free(comp);
  return 0;
}

int main(int argc, char **argv) {
  int scale = 24;
  const char *in_path = NULL;
  const char *out_path = NULL;

  for (int i = 1; i < argc; i++) {
    if (strcmp(argv[i], "-s") == 0 && i + 1 < argc) {
      scale = atoi(argv[++i]);
    } else if (!in_path) {
      in_path = argv[i];
    } else if (!out_path) {
      out_path = argv[i];
    }
  }
  if (!in_path || !out_path || scale < 1) {
    fprintf(stderr, "Usage: blc-png [-s scale] <input.pbm> <output.png>\n");
    return 1;
  }

  FILE *in = fopen(in_path, "r");
  if (!in) { perror("fopen input"); return 1; }
  char magic[4] = {0};
  int w = 0, h = 0;
  if (fscanf(in, "%3s %d %d", magic, &w, &h) != 3 || strcmp(magic, "P1") != 0 || w <= 0 || h <= 0) {
    fprintf(stderr, "Invalid P1 PBM header\n");
    fclose(in);
    return 1;
  }
  uint8_t *src = malloc((size_t)w * (size_t)h);
  if (!src) { fclose(in); return 1; }
  for (int i = 0; i < w * h; i++) {
    int v = 0;
    if (fscanf(in, "%d", &v) != 1) { free(src); fclose(in); return 1; }
    src[i] = v ? 1 : 0;
  }
  fclose(in);

  uint32_t sw = (uint32_t)(w * scale), sh = (uint32_t)(h * scale);
  uint8_t *scaled = malloc((size_t)sw * (size_t)sh);
  if (!scaled) { free(src); return 1; }
  for (uint32_t y = 0; y < sh; y++)
    for (uint32_t x = 0; x < sw; x++)
      scaled[y * sw + x] = src[(y / (uint32_t)scale) * (uint32_t)w + (x / (uint32_t)scale)];

  int rc = write_png(out_path, sw, sh, scaled);
  free(src);
  free(scaled);
  return rc;
}
