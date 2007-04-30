#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#include <unistd.h>
#include <errno.h>

#include <sys/types.h>
#include <sys/stat.h>

#include <fcntl.h>

char *a_outputfile=NULL;
int a_asm=0;

int f_height, f_width;

void print_syntax()
{
	printf("PGM2SCR, Convert a portable graymap to Galaksija framebuffer\n");
	printf("Copyright (c) 2007 Tomaz Solc\n\n");
	printf("SYNTAX: pgm2scr [ options ] -o out-file.scr in-file.pgm\n\n");
	printf("Available options:	"
	       "\n"
	       "Bug reports to tomaz.solc@tablix.org\n"
	       );
	exit(0);
}

int read_pgm(char *infile)
{
	FILE *f;
	int r;

	f=fopen(infile, "r");
	if(f==NULL) {
		perror("pgm2scr");
		return -1;
	}

	while(fscanf(f, "%d %d", &f_width, &f_height)!=2);

	fscanf(f, "%d", &r);

	printf("%d %d", f_width, f_height);

	fclose(f);
		
	return 0;
}

int main(int argc, char **argv)
{
	int c;

	int fd,n,r;
	struct gtp_block *blk;

        while ((c=getopt(argc, argv, "ho:"))!=-1) {
                switch (c) {
                        case 'h': print_syntax();
				  return 0;
				  break;
			case 'o': a_outputfile=strdup(optarg);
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

	read_pgm(argv[optind]);
	
	return 0;
}
