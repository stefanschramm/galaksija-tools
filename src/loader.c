#include <stdio.h>

#include "gtp.h"
#include "endian.h"

int loader_standard(struct gtp_block *dest)
{
	unsigned int realdatalen, datalen, start, end;
	int n;
	unsigned char checksum;
	unsigned char realchecksum;

	start=le2h_short(&dest->data[1]);
	end=le2h_short(&dest->data[3]);

	printf("    Start addr: 0x%04x\n", start);
	printf("      End addr: 0x%04x\n", end);

	realdatalen = end - start;
	datalen = dest->len - 6;

	if(datalen > realdatalen) {
		printf("%u bytes of junk after checksum\n", 
							datalen - realdatalen);
		datalen=realdatalen;
	} else if(datalen < realdatalen) {
		printf("missing %u bytes in data block\n", 
							realdatalen - datalen);
	}

	realchecksum = dest->data[datalen + 5];

	checksum=0;
	for(n=0;n<datalen+5;n++) {
		checksum=checksum + dest->data[n];
	}

	checksum=0xff - checksum;

	if(checksum != realchecksum) {
		printf("checksum error\n");
	}

	return 0;
}
