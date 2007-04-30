#define 	GTP_BLOCK_STANDARD	0x00
#define		GTP_BLOCK_TURBO		0x01
#define		GTP_BLOCK_NAME		0x10

struct gtp_block {
	unsigned char id;
	unsigned int len;
	unsigned char *data;
};

struct gtp_block *gtp_block_new();
void gtp_block_free(struct gtp_block *dest);

int gtp_header_read(int fd);
int gtp_block_read(struct gtp_block *dest, int fd);

int gtp_block_run(struct gtp_block *dest, int n);

int gtp_block_run_unimplemented(struct gtp_block *dest);
int gtp_block_run_unknown(struct gtp_block *dest);
int gtp_block_run_name(struct gtp_block *dest);
int gtp_block_run_standard(struct gtp_block *dest);
