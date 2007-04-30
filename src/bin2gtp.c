#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#include <unistd.h>
#include <errno.h>

#include <sys/types.h>
#include <sys/stat.h>

#include <fcntl.h>

#include "endian.h"

char *a_outputfile=NULL;
char *a_name=NULL;

#define LOADER_LEN 	15

const char loader[] = "\001\000A=USR(&2C3A)\015";

void print_syntax()
{
	printf("BIN2GTP, Encapsulate Z80 machine code into Galaksija Tape Format\n");
	printf("Copyright (c) 2007 Tomaz Solc\n\n");
	printf("SYNTAX: bin2gtp [ options ] -o out-file.gtp in-file.bin\n\n");
	printf("Available options:	-n name		Name for the data block on the tape\n"
	       "                                        [default is the name of the binary]\n"
	       "\n"
	       "Bug reports to tomaz.solc@tablix.org\n"
	       );
	exit(0);
}

int main(int argc, char **argv)
{
	int c;

	int fd,n;
	struct stat st;

	unsigned char b[4];

	unsigned char *data;
	int datalen;
	unsigned char cksum;

        while ((c=getopt(argc, argv, "ho:n:"))!=-1) {
                switch (c) {
                        case 'h': print_syntax();
				  return 0;
				  break;
			case 'o': a_outputfile=strdup(optarg);
				  break;
			case 'n': a_name=strdup(optarg);
				  break;
                }
        }

        if (!(optind<argc)) {
                printf("Missing input file name. Try -h for help\n");
		return 1;
        }

	if(a_outputfile==NULL) {
                printf("Missing output file name. Try -h for help\n");
		return 1;
	}

	if(a_name==NULL) {
		a_name=strdup(argv[optind]);
	}

	stat(argv[optind], &st);

	datalen=5+4+st.st_size+LOADER_LEN;
	data=malloc(datalen);

	data[0]=0xa5;			/* Magic byte */
	h2le_short(0x2c36, &data[1]);	/* Start addr */
	h2le_short(0x2c36+4+st.st_size+LOADER_LEN, &data[3]);
					/* End addr */

	h2le_short(0x2c3a+st.st_size, &data[5]);
	h2le_short(0x2c3a+st.st_size+LOADER_LEN, &data[7]);

	fd=open(argv[optind], O_RDONLY);
	if(fd<0) {
		perror("bin2gtp");
		return 1;
	}
	read(fd, &data[9], st.st_size); /* Payload */
	close(fd);

	memcpy(&data[9+st.st_size], loader, LOADER_LEN); 
					/* Loader */

	cksum=0;
	for(n=0;n<datalen;n++) {
		cksum+=data[n];
	}
	cksum=0xff-cksum;

	fd=creat(a_outputfile, 0644);
	if(fd<0) {
		perror("bin2gtp");
		return 1;
	}

	/* **** GTP Header **** */

	/* *** Name block *** */

	b[0]=0x10; 
	write(fd, b, 1);			/* ID */

	h2le_int(strlen(a_name)+1, b);
	write(fd, b, 4);			/* Length */

	write(fd, a_name, strlen(a_name)+1);	/* Content */

	/* *** Data block *** */

	b[0]=0x00;
	write(fd, b, 1);			/* ID */

	h2le_int(datalen+1, b);
	write(fd, b, 4);			/* Length */

	write(fd, data, datalen);		/* Data */
	write(fd, &cksum, 1);			/* Checksum */

	close(fd);

	free(data);

	return 0;
}
