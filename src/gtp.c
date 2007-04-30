#include <stdio.h>
#include <stdlib.h>

#include <unistd.h>

#include "gtp.h"
#include "endian.h"
#include "loader.h"
#include "modulation.h"

struct gtp_block *gtp_block_new()
{
	struct gtp_block *dest;

	dest=calloc(1, sizeof(*dest));
	if(dest==NULL) {
		fprintf(stderr, "Can't allocate memory\n");
		return NULL;
	}

	return dest;
}

void gtp_block_free(struct gtp_block *dest)
{
	if(dest->data!=NULL) free(dest->data);
	free(dest);
}

/* returns: -1 on error, 0 on success, 1 on EOF */
int gtp_block_read(struct gtp_block *dest, int fd)
{
	unsigned char buff[5];
	int r;

	r=read(fd, &buff, 5);

	if(r==0) {
		/* end of file */
		return 1;
	} else if(r<0) {
		perror("gtp2wav");
		return -1;
	} else if(r!=5) {
		fprintf(stderr, "Incomplete block header at the end of file. "
				  "Ignoring.\n");
		return 1;
	}

	dest->id = buff[0];
	dest->len = le2h_int(&buff[1]);

	/* printf("%u %u\n", dest->id, dest->len); */

	dest->data = calloc(dest->len, sizeof(*dest->data));
	if(dest->data==NULL) {
		fprintf(stderr, "Can't allocate memory\n");
		return -1;
	}

	r=read(fd, dest->data, dest->len);

	if(r<0) {
		perror("gtp2wav");
		return -1;
	} else if(r!=dest->len) {
		fprintf(stderr, "Incomplete block at the end of file. "
				  "Ignoring.\n");
		return 1;
	}

	return 0;
}

int gtp_header_read(int fd)
{
	return 0;
}

int gtp_block_run(struct gtp_block *dest, int n)
{
	int r;

	printf("--- block %d (%u bytes) ---\n", n, dest->len);

	switch(dest->id) {
		case GTP_BLOCK_STANDARD:
			r=gtp_block_run_standard(dest);
			break;
		case GTP_BLOCK_TURBO:
			r=gtp_block_run_unimplemented(dest);
			break;
		case GTP_BLOCK_NAME:
			r=gtp_block_run_name(dest);
			break;
		default:
			r=gtp_block_run_unknown(dest);
			break;
	}

	if(r) {
		return -1;
	} else {
		return 0;
	}
}

int gtp_block_run_unimplemented(struct gtp_block *dest)
{
	printf("Handling of block ID %02x is not implemented. Sorry.\n",
								dest->id);
	return 0;
}

int gtp_block_run_unknown(struct gtp_block *dest)
{
	printf("Block ID %02x is unknown (corrupted file or "
			"outdated version of gtp2wav).\n", dest->id);
	return 0;
}

int gtp_block_run_name(struct gtp_block *dest)
{
	if(dest->data[dest->len-1]!=0) {
		printf("Corrupted name block. Not NULL terminated.\n");
		return -1;
	}
	printf("NAME : %s\n", dest->data);
	return 0;
}

int gtp_block_run_standard(struct gtp_block *dest)
{
	if(dest->data[0]!=0xa5) {
		printf("Corrupted standard block (wrong magic byte).\n");
		return -1;
	}

	if(dest->len<6) {
		printf("Corrupted standard block (too short).\n");
		return -1;
	}

	if(dest->data[1]==0xff) {
		printf("STANDARD DATA BLOCK : Galaksija Plus - header\n");
	} else {
		printf("STANDARD DATA BLOCK : Galaksija\n");
		loader_standard(dest);
	}

	if(mod_interblock_pause()) return -1;
	if(mod_sync()) return -1;
	if(mod_interbyte_pause()) return -1;
	if(mod_block(dest->data, dest->len)) return -1;
	return 0;
}
